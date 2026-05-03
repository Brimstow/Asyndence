import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists JWT tokens securely using platform-specific keystores.
///
/// Keys are stored in:
/// - Windows: Windows Credential Manager
/// - macOS: Keychain
/// - Linux: libsecret
class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'pulse_access_token';
  static const _refreshTokenKey = 'pulse_refresh_token';

  /// Persist both tokens after successful authentication.
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    }
  }

  /// Read the current access token, or `null` if not stored.
  Future<String?> getAccessToken() =>
      _storage.read(key: _accessTokenKey);

  /// Read the current refresh token, or `null` if not stored.
  Future<String?> getRefreshToken() =>
      _storage.read(key: _refreshTokenKey);

  /// Remove all stored tokens (sign-out).
  Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  /// Check whether any tokens are stored.
  Future<bool> hasTokens() async {
    final token = await _storage.read(key: _accessTokenKey);
    return token != null;
  }
}
