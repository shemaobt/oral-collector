import 'dart:convert';
import 'dart:io' show FileSystemException;

import 'package:cross_file/cross_file.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/domain/entities/user.dart';
import '../../features/project/data/project_cache.dart';
import '../../features/project/presentation/notifiers/project_notifier.dart';
import '../../features/sync/data/providers.dart';
import '../errors/app_exception.dart';
import '../observability/error_reporter.dart';
import '../providers/secure_storage_provider.dart';
import 'auth_repository.dart';
import 'auth_state.dart';
import 'providers.dart';

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _cachedUserKey = 'cached_user';
  static const _leftoversKey = 'sign_out_leftovers';
  static const _errSecDuplicateItem = -25299;

  FlutterSecureStorage get _storage => ref.read(secureStorageProvider);
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<bool>? _inFlightRefresh;
  int _session = 0;
  int _signingOut = 0;
  bool _leftovers = false;

  bool holdsLeftoversOfSignOut() => _leftovers;

  Future<void> _storageQueue = Future.value();

  bool _isCurrent(int session) => session == _session && _signingOut == 0;

  @override
  AuthState build() {
    return const AuthState();
  }

  /// Local-only session restore (token + cached user). Fast and never throws,
  /// so the startup gate can await it before the router decides the first route
  /// without a logged-out flash and without blocking on the network.
  Future<void> restoreSession() async {
    try {
      final prefs = await _readablePreferences();
      _leftovers = prefs?.getBool(_leftoversKey) ?? false;
      if (_leftovers) return await _clearLeftovers();
      if (await _isFreshInstall()) {
        await _keepLeftoversReporting();
        return await _clearLeftovers();
      }

      final accessToken = await _storage.read(key: _accessTokenKey);
      if (accessToken == null) return;

      final cached = await _readCachedUser();
      if (cached != null) {
        state = state.copyWith(currentUser: cached, clearError: true);
      }
    } on Exception {
      // Keychain read failure at boot → stay logged out; the router sends the
      // user to login rather than wedging the splash.
    }
  }

  /// Online half of auto-login: refreshes the cached user against the server.
  /// Runs after [restoreSession] (and after the startup gate), so a slow or
  /// offline getMe never delays first frame.
  Future<void> refreshSessionIfOnline() async {
    if (_leftovers) return;
    final session = _session;
    final accessToken = await _storage.read(key: _accessTokenKey);
    if (accessToken == null) return;

    final online = await ref.read(connectivityServiceProvider).isOnline;
    if (!online || !_isCurrent(session)) return;

    if (state.currentUser == null) {
      state = state.copyWith(isLoading: true, clearError: true);
    }

    try {
      final user = await _repo.getMe(accessToken);
      if (!await _writeIfCurrent(session, () => _storeUser(user))) return;
      state = state.copyWith(currentUser: user, isLoading: false);
    } on UnauthorizedException {
      try {
        final refreshed = await _tryRefresh();
        if (!refreshed && _isCurrent(session)) {
          await _clearTokensOrKeepLeftovers();
          state = const AuthState();
        }
      } on Exception {
        // Refresh transitório no boot: preserva a sessão em cache (offline-first).
        state = state.copyWith(isLoading: false);
      }
    } on Exception {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> tryAutoLogin() async {
    await restoreSession();
    await refreshSessionIfOnline();
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final result = await _repo.login(email, password);
      await _handOverProjects(result.user);
      await _storeTokens(result.accessToken, result.refreshToken);
      await _storeUser(result.user);
      await _forgetLeftovers();
      state = state.copyWith(currentUser: result.user, isLoading: false);
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  Future<void> signup(
    String email,
    String password, {
    String? displayName,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final result = await _repo.signup(email, password, displayName);
      await _handOverProjects(result.user);
      await _storeTokens(result.accessToken, result.refreshToken);
      await _storeUser(result.user);
      await _forgetLeftovers();
      state = state.copyWith(currentUser: result.user, isLoading: false);
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  Future<bool> updateProfile({String? displayName}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final session = _session;

    try {
      final accessToken = await _storage.read(key: _accessTokenKey);
      if (accessToken == null) throw Exception('Not authenticated');

      final user = await _repo.updateMe(accessToken, displayName: displayName);
      if (!await _writeIfCurrent(session, () => _storeUser(user))) return false;
      state = state.copyWith(currentUser: user, isLoading: false);
      return true;
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      if (_isCurrent(session)) {
        state = state.copyWith(isLoading: false, error: e);
      }
      return false;
    }
  }

  Future<void> uploadAvatar(XFile photo, {void Function()? onSent}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final session = _session;

    try {
      final accessToken = await _storage.read(key: _accessTokenKey);
      if (accessToken == null) throw Exception('Not authenticated');

      final imageUrl = await _repo.uploadImage(accessToken, photo);
      onSent?.call();
      final user = await _repo.updateMe(accessToken, avatarUrl: imageUrl);
      if (!await _writeIfCurrent(session, () => _storeUser(user))) return;
      state = state.copyWith(currentUser: user, isLoading: false);
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      if (_isCurrent(session)) {
        state = state.copyWith(isLoading: false, error: e);
      }
      rethrow;
    }
  }

  Future<bool> handleUnauthorized() async {
    if (_leftovers) return false;
    final session = _session;
    final refreshed = await _tryRefresh();
    if (!refreshed && _isCurrent(session)) {
      await _clearTokensOrKeepLeftovers();
      state = const AuthState();
    }
    return refreshed;
  }

  Future<bool> deleteAccount() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final accessToken = await _storage.read(key: _accessTokenKey);
      if (accessToken == null) throw Exception('Not authenticated');

      await _repo.deleteAccount(accessToken);
      await _clearTokensOrKeepLeftovers();
      state = const AuthState();
      return true;
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      state = state.copyWith(isLoading: false, error: e);
      return false;
    }
  }

  Future<void> logout() async {
    _signingOut++;
    final String? refreshToken;
    try {
      refreshToken = await _storage
          .read(key: _refreshTokenKey)
          .onError<PlatformException>((_, _) => null);
      await _serialized(_clearTokensOrKeepLeftovers);
    } finally {
      _signingOut--;
      _session++;
      _inFlightRefresh = null;
    }
    state = const AuthState();
    if (refreshToken == null) return;
    try {
      await _repo.logout(refreshToken);
    } on NetworkException {
      return;
    } on TimeoutException {
      return;
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
    }
  }

  Future<void> _handOverProjects(User user) async {
    if (await claimSavedProjects(user.id)) {
      ref.invalidate(projectNotifierProvider);
    }
  }

  Future<void> _storeTokens(String accessToken, String refreshToken) async {
    await _writeIdempotent(_accessTokenKey, accessToken);
    await _writeIdempotent(_refreshTokenKey, refreshToken);
  }

  Future<T> _serialized<T>(Future<T> Function() operation) {
    final result = _storageQueue.then((_) => operation());
    _storageQueue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<bool> _writeIfCurrent(int session, Future<void> Function() write) =>
      _serialized(() async {
        if (!_isCurrent(session)) return false;
        await write();
        return true;
      });

  Future<void> _clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _cachedUserKey);
  }

  Future<void> _clearTokensOrKeepLeftovers() =>
      _clearTokens().onError<PlatformException>((e, st) {
        ref.read(errorReporterProvider).reportError(e, st);
        return _keepLeftoversReporting();
      });

  Future<void> _keepLeftoversReporting() =>
      _keepLeftovers().onError<PlatformException>(
        (e, st) => ref.read(errorReporterProvider).reportError(e, st),
      );

  Future<bool> _isFreshInstall() async {
    try {
      return !await ref.read(databaseFileExistsProvider)();
    } on FileSystemException {
      return false;
    }
  }

  Future<void> _saved(Future<bool> write) async {
    if (!await write) throw PlatformException(code: 'preferences_not_saved');
  }

  Future<SharedPreferences?> _readablePreferences() =>
      SharedPreferences.getInstance()
          .then<SharedPreferences?>((prefs) => prefs)
          .onError<PlatformException>((_, _) => null);

  Future<void> _keepLeftovers() async {
    _leftovers = true;
    final prefs = await SharedPreferences.getInstance();
    await _saved(prefs.setBool(_leftoversKey, true));
  }

  Future<void> _clearLeftovers() async {
    await _clearTokens();
    await _forgetLeftovers();
  }

  Future<void> _forgetLeftovers() async {
    if (!_leftovers) return;
    final prefs = await SharedPreferences.getInstance();
    await _saved(prefs.remove(_leftoversKey));
    _leftovers = false;
  }

  Future<void> _storeUser(User user) =>
      _writeIdempotent(_cachedUserKey, jsonEncode(user.toJson()));

  // errSecDuplicateItem: o write do plugin faz upsert, mas quando seu precheck
  // containsKey não casa o item existente (ex.: a accessibility mudou — ENG-128)
  // ele cai no SecItemAdd e colide. O delete do plugin é accessibility-agnóstico,
  // então remover + regravar recupera; outras PlatformException propagam.
  Future<void> _writeIdempotent(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on PlatformException catch (e) {
      final isDuplicate =
          e.details == _errSecDuplicateItem ||
          (e.message?.contains('$_errSecDuplicateItem') ?? false) ||
          (e.message?.toLowerCase().contains('already exists') ?? false);
      if (!isDuplicate) rethrow;
      await _storage.delete(key: key);
      await _storage.write(key: key, value: value);
    }
  }

  Future<User?> _readCachedUser() async {
    final raw = await _storage.read(key: _cachedUserKey);
    if (raw == null) return null;
    try {
      return User.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null; // corrupt cached user → treat as no cache (incl. cast Errors)
    }
  }

  // Single-flight: concurrent callers share ONE in-flight refresh, so N
  // simultaneous 401s trigger a single token rotation (ENG-136). Must stay
  // non-async: the slot has to be assigned before any await, or the race
  // returns.
  Future<bool> _tryRefresh() {
    final inFlight = _inFlightRefresh;
    if (inFlight != null) return inFlight;
    late final Future<bool> refresh;
    refresh = _doTryRefresh().whenComplete(() {
      if (identical(_inFlightRefresh, refresh)) _inFlightRefresh = null;
    });
    return _inFlightRefresh = refresh;
  }

  Future<bool> _doTryRefresh() async {
    final session = _session;
    try {
      final refreshToken = await _storage.read(key: _refreshTokenKey);
      if (refreshToken == null) return false;

      final tokens = await _repo.refreshToken(refreshToken);
      final stored = await _writeIfCurrent(
        session,
        () => _storeTokens(tokens.accessToken, tokens.refreshToken),
      );
      if (!stored) return false;

      final user = await _repo.getMe(tokens.accessToken);
      if (!await _writeIfCurrent(session, () => _storeUser(user))) {
        return false;
      }
      state = state.copyWith(currentUser: user, isLoading: false);
      return true;
    } on UnauthorizedException {
      return false;
    }
    // Outras exceções (rede/timeout/5xx/parse) são transitórias: propagam para a
    // request falhar como erro de rede, preservando a sessão (ENG-141).
  }
}
