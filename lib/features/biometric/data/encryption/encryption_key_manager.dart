import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive.dart';

/// Manages encryption keys for Hive database using platform secure storage.
///
/// Keys are stored in:
/// - iOS/macOS: Keychain
/// - Android: KeyStore
/// - Windows: Credential Manager
/// - Linux: Secret Service API (libsecret)
class EncryptionKeyManager {
  static const String _keyName = 'asyndence_biometric_db_key';
  static const String _keyVersionName = 'asyndence_biometric_db_key_version';

  final FlutterSecureStorage _secureStorage;

  EncryptionKeyManager({FlutterSecureStorage? secureStorage})
    : _secureStorage =
          secureStorage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  /// Get or create the encryption key for Hive database.
  ///
  /// If no key exists, generates a new 256-bit AES key and stores it securely.
  /// Returns the key as a Uint8List for use with HiveAesCipher.
  Future<Uint8List> getOrCreateKey() async {
    try {
      // Try to read existing key
      final existingKey = await _secureStorage.read(key: _keyName);

      if (existingKey != null) {
        // Decode base64 key
        return base64Decode(existingKey);
      }

      // Generate new key
      final newKey = Hive.generateSecureKey();

      // Store key securely
      await _secureStorage.write(key: _keyName, value: base64Encode(newKey));

      // Store key version for future rotation support
      await _secureStorage.write(key: _keyVersionName, value: '1');

      return Uint8List.fromList(newKey);
    } catch (e) {
      throw EncryptionKeyException(
        'Failed to get or create encryption key: $e',
      );
    }
  }

  /// Delete the encryption key from secure storage.
  ///
  /// WARNING: This will make all encrypted data unrecoverable.
  /// Only use when resetting the app or during uninstall.
  Future<void> deleteKey() async {
    try {
      await _secureStorage.delete(key: _keyName);
      await _secureStorage.delete(key: _keyVersionName);
    } catch (e) {
      throw EncryptionKeyException('Failed to delete encryption key: $e');
    }
  }

  /// Check if an encryption key exists.
  Future<bool> hasKey() async {
    try {
      final key = await _secureStorage.read(key: _keyName);
      return key != null;
    } catch (e) {
      return false;
    }
  }

  /// Get the current key version.
  ///
  /// Returns null if no key exists or version is not set.
  /// Used for key rotation in future versions.
  Future<int?> getKeyVersion() async {
    try {
      final version = await _secureStorage.read(key: _keyVersionName);
      return version != null ? int.tryParse(version) : null;
    } catch (e) {
      return null;
    }
  }

  /// Rotate the encryption key (future feature).
  ///
  /// This would involve:
  /// 1. Decrypt all data with old key
  /// 2. Generate new key
  /// 3. Re-encrypt all data with new key
  /// 4. Update key version
  ///
  /// Not implemented yet - requires careful migration strategy.
  Future<void> rotateKey() async {
    throw UnimplementedError(
      'Key rotation not yet implemented. '
      'Requires data migration strategy.',
    );
  }
}

/// Exception thrown when encryption key operations fail.
class EncryptionKeyException implements Exception {
  final String message;

  EncryptionKeyException(this.message);

  @override
  String toString() => 'EncryptionKeyException: $message';
}

