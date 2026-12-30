import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'secure_session_storage.dart';

/// Android Keystore-backed session storage.
class FlutterSecureSessionStorage implements SecureSessionStorage {
  FlutterSecureSessionStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
        );
  final FlutterSecureStorage _storage;
  static const _access = 'nexus.access';
  static const _refresh = 'nexus.refresh';
  static const _device = 'nexus.device';

  @override Future<void> saveAccessToken(String token) => _storage.write(key: _access, value: token);
  @override Future<String?> readAccessToken() => _storage.read(key: _access);
  @override Future<void> saveRefreshToken(String token) => _storage.write(key: _refresh, value: token);
  @override Future<String?> readRefreshToken() => _storage.read(key: _refresh);
  @override Future<void> saveDeviceId(String deviceId) => _storage.write(key: _device, value: deviceId);
  @override Future<String?> readDeviceId() => _storage.read(key: _device);
  @override Future<void> clearAll() => _storage.deleteAll();
}
