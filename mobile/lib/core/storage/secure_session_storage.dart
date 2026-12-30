/// Contract for storing sensitive session tokens and device identity metadata.
///
/// Production Android builds MUST bind this interface to Android Keystore
/// (via flutter_secure_storage or native Kotlin channel), never plaintext SQLite
/// or SharedPreferences.
abstract class SecureSessionStorage {
  Future<void> saveAccessToken(String token);
  Future<String?> readAccessToken();

  Future<void> saveRefreshToken(String token);
  Future<String?> readRefreshToken();

  Future<void> saveDeviceId(String deviceId);
  Future<String?> readDeviceId();

  Future<void> clearAll();
}

/// In-memory implementation strictly for unit tests and local development stubs.
class InMemorySecureSessionStorage implements SecureSessionStorage {
  String? _accessToken;
  String? _refreshToken;
  String? _deviceId;

  @override
  Future<void> saveAccessToken(String token) async => _accessToken = token;

  @override
  Future<String?> readAccessToken() async => _accessToken;

  @override
  Future<void> saveRefreshToken(String token) async => _refreshToken = token;

  @override
  Future<String?> readRefreshToken() async => _refreshToken;

  @override
  Future<void> saveDeviceId(String deviceId) async => _deviceId = deviceId;

  @override
  Future<String?> readDeviceId() async => _deviceId;

  @override
  Future<void> clearAll() async {
    _accessToken = null;
    _refreshToken = null;
    _deviceId = null;
  }
}
