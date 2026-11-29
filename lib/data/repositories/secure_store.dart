import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Sensitive values: API tokens and the hashed app-lock PIN.
///
/// Backed by the Android Keystore (AES-GCM, RSA-OAEP key wrapping) and the
/// iOS Keychain (`first_unlock_this_device` – readable by background tasks
/// after the first unlock, never synced to iCloud or included in backups).
class SecureStore {
  SecureStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
          );

  final FlutterSecureStorage _storage;

  static String _tokenKey(int profileId) => 'profile.$profileId.token';
  static const _pinKey = 'lock.pin';

  Future<String?> readToken(int profileId) => _storage.read(key: _tokenKey(profileId));

  Future<void> writeToken(int profileId, String token) => _storage.write(key: _tokenKey(profileId), value: token);

  Future<void> deleteToken(int profileId) => _storage.delete(key: _tokenKey(profileId));

  /// `salt:iterations:hash` – see `PinHasher`.
  Future<String?> readPinHash() => _storage.read(key: _pinKey);

  Future<void> writePinHash(String value) => _storage.write(key: _pinKey, value: value);

  Future<void> deletePinHash() => _storage.delete(key: _pinKey);
}
