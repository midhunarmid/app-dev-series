import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Tokens {
  const Tokens({required this.access, required this.refresh});
  final String access;
  final String refresh;
}

/// The session 25 warm-up fix: the refresh token lives in secure storage (Keychain on iOS,
/// Keystore-backed on Android), never in shared_preferences. The short-lived access token
/// stays in memory only.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;

  static const _refreshKey = 'refresh_token';
  String? _access;

  String? get access => _access;

  Future<void> save(Tokens t) async {
    await _storage.write(key: _refreshKey, value: t.refresh);
    _access = t.access;
  }

  Future<String?> refreshToken() => _storage.read(key: _refreshKey);

  /// On logout AND on account deletion. Clear the database too (session 25, "Clear on logout").
  Future<void> clear() async {
    _access = null;
    await _storage.delete(key: _refreshKey);
  }
}
