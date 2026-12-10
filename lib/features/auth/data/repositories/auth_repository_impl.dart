import 'dart:convert';

import 'package:cross_file/cross_file.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as p;

import '../../../../core/auth/auth_repository.dart';
import '../../../../core/config/env.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/error_boundary.dart';
import '../../../../core/network/response_decoder.dart';
import '../../../../core/serialization/safe_read.dart';
import '../../domain/entities/user.dart';

class AuthRepositoryImpl implements AuthRepository {
  static const Duration _apiTimeout = Duration(seconds: 30);

  final http.Client _client;

  AuthRepositoryImpl({http.Client? client}) : _client = client ?? http.Client();

  String get _baseUrl => Env.backendUrl;

  @override
  Future<({User user, String accessToken, String refreshToken})> login(
    String email,
    String password,
  ) async {
    final response = await guard(
      () => _client
          .post(
            Uri.parse('$_baseUrl/api/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(_apiTimeout),
    );
    if (response.statusCode != 200) throwForResponse(response);

    final data = decodeObject(response);
    final tokens = readMap(data, 'tokens');
    return (
      user: User.fromJson(readMap(data, 'user')),
      accessToken: readString(tokens, 'access_token'),
      refreshToken: readString(tokens, 'refresh_token'),
    );
  }

  @override
  Future<({User user, String accessToken, String refreshToken})> signup(
    String email,
    String password,
    String? displayName,
  ) async {
    final body = <String, dynamic>{
      'email': email,
      'password': password,
      'app_key': 'oral-collector',
    };
    if (displayName != null) {
      body['display_name'] = displayName;
    }

    final response = await guard(
      () => _client
          .post(
            Uri.parse('$_baseUrl/api/auth/signup'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_apiTimeout),
    );
    if (response.statusCode != 201) throwForResponse(response);

    final data = decodeObject(response);
    final tokens = readMap(data, 'tokens');
    return (
      user: User.fromJson(readMap(data, 'user')),
      accessToken: readString(tokens, 'access_token'),
      refreshToken: readString(tokens, 'refresh_token'),
    );
  }

  @override
  Future<({String accessToken, String refreshToken})> refreshToken(
    String token,
  ) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/auth/refresh'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refresh_token': token}),
    );

    guardResponse(response);
    if (response.statusCode != 200) {
      throw Exception('Token refresh failed: ${response.body}');
    }

    final data = decodeObject(response);
    return (
      accessToken: readString(data, 'access_token'),
      refreshToken: readString(data, 'refresh_token'),
    );
  }

  @override
  Future<void> logout(String refreshToken) async {
    final response = await guard(
      () => _client
          .post(
            Uri.parse('$_baseUrl/api/auth/logout'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refresh_token': refreshToken}),
          )
          .timeout(const Duration(seconds: 10)),
    );
    if (response.statusCode != 204) throwForResponse(response);
  }

  @override
  Future<User> getMe(String accessToken) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/auth/me'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );

    guardResponse(response);
    if (response.statusCode != 200) {
      throw Exception('Failed to get user: ${response.body}');
    }

    final data = decodeObject(response);
    return User.fromJson(data);
  }

  @override
  Future<User> updateMe(
    String accessToken, {
    String? displayName,
    String? avatarUrl,
  }) async {
    final body = <String, dynamic>{};
    if (displayName != null) body['display_name'] = displayName;
    if (avatarUrl != null) body['avatar_url'] = avatarUrl;

    final response = await _client.patch(
      Uri.parse('$_baseUrl/api/auth/me'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(body),
    );

    guardResponse(response);
    if (response.statusCode != 200) {
      throw Exception('Failed to update profile: ${response.body}');
    }

    final data = decodeObject(response);
    return User.fromJson(data);
  }

  @override
  Future<String> uploadImage(
    String accessToken,
    XFile file, {
    String folder = 'avatars',
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/api/uploads/image?folder=$folder'),
    );
    request.headers['Authorization'] = 'Bearer $accessToken';

    final declared = file.mimeType;
    final mimeType = declared != null && declared.isNotEmpty
        ? MediaType.parse(declared)
        : switch (p.extension(file.name).toLowerCase()) {
            '.png' => MediaType('image', 'png'),
            '.webp' => MediaType('image', 'webp'),
            _ => MediaType('image', 'jpeg'),
          };

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        await file.readAsBytes(),
        filename: file.name,
        contentType: mimeType,
      ),
    );

    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 200) {
      throw Exception('Failed to upload image: ${response.body}');
    }

    final data = decodeObject(response);
    return readString(data, 'url');
  }

  @override
  Future<void> deleteAccount(String accessToken) async {
    final response = await _client.delete(
      Uri.parse('$_baseUrl/api/auth/me'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );

    guardResponse(response);
    if (response.statusCode != 200) {
      throw Exception('Failed to delete account: ${response.body}');
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    final response = await guard(
      () => _client
          .post(
            Uri.parse('$_baseUrl/api/auth/forgot-password'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'app_key': 'oral-collector'}),
          )
          .timeout(_apiTimeout),
    );
    if (response.statusCode != 200) throwForResponse(response);
  }

  @override
  Future<bool> checkResetLink(String token) async {
    final response = await guard(
      () => _client
          .post(
            Uri.parse('$_baseUrl/api/auth/reset-password/validate'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'token': token}),
          )
          .timeout(_apiTimeout),
    );
    if (response.statusCode != 200) throwForResponse(response);
    return readBool(decodeObject(response), 'valid');
  }

  @override
  Future<void> resetPassword(String token, String newPassword) async {
    final response = await guard(
      () => _client
          .post(
            Uri.parse('$_baseUrl/api/auth/reset-password'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'token': token, 'password': newPassword}),
          )
          .timeout(_apiTimeout),
    );
    if (response.statusCode != 200) throwForResponse(response);
  }
}
