import 'package:cross_file/cross_file.dart';

import '../../features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<({User user, String accessToken, String refreshToken})> login(
    String email,
    String password,
  );

  Future<({User user, String accessToken, String refreshToken})> signup(
    String email,
    String password,
    String? displayName,
  );

  Future<({String accessToken, String refreshToken})> refreshToken(
    String token,
  );

  Future<void> logout(String refreshToken);

  Future<User> getMe(String accessToken);

  Future<User> updateMe(
    String accessToken, {
    String? displayName,
    String? avatarUrl,
  });

  Future<String> uploadImage(String accessToken, XFile file, {String folder});

  Future<void> deleteAccount(String accessToken);

  Future<void> requestPasswordReset(String email);

  Future<bool> checkResetLink(String token);

  Future<void> resetPassword(String token, String newPassword);
}
