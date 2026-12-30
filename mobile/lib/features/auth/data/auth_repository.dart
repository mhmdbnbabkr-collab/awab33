import '../../../core/network/nexus_api_client.dart';
import '../../../core/storage/secure_session_storage.dart';

class AuthRepository {
  AuthRepository(this._api, this._storage);
  final NexusApiClient _api;
  final SecureSessionStorage _storage;

  Future<Map<String, dynamic>> register({required String username, required String displayName, required String phone, required String password, required String deviceName}) async {
    final response = await _api.dio.post('/auth/register', data: {
      'username': username, 'displayName': displayName, 'phone': phone,
      'password': password, 'deviceName': deviceName, 'platform': 'android', 'appVersion': '0.1.0'
    });
    return _saveSession(response.data);
  }

  Future<Map<String, dynamic>> login({required String identifier, required String password, required String deviceName}) async {
    final response = await _api.dio.post('/auth/login', data: {
      'identifier': identifier, 'password': password, 'deviceName': deviceName,
      'platform': 'android', 'appVersion': '0.1.0'
    });
    return _saveSession(response.data);
  }

  Future<Map<String, dynamic>> me() async => (await _api.dio.get('/auth/me')).data as Map<String, dynamic>;

  Future<Map<String, dynamic>> _saveSession(dynamic raw) async {
    if (raw is! Map) throw const FormatException('استجابة تسجيل الدخول غير متوقعة');
    final data = Map<String, dynamic>.from(raw);
    // NestJS AuthService returns { user, device, tokens: { ... } }.
    // Accept the historical flat shape too so older development servers remain usable.
    final tokenPayload = data['tokens'] is Map
        ? Map<String, dynamic>.from(data['tokens'] as Map)
        : data;
    final access = tokenPayload['accessToken'];
    final refresh = tokenPayload['refreshToken'];
    if (access is! String || access.isEmpty ||
        refresh is! String || refresh.isEmpty) {
      throw const FormatException('الخادم لم يرجع رموز الجلسة المطلوبة');
    }
    await _storage.saveAccessToken(access);
    await _storage.saveRefreshToken(refresh);
    final device = data['device'];
    if (device is Map && device['id'] is String) {
      await _storage.saveDeviceId(device['id'] as String);
    }
    return data;
  }

  Future<void> logout() async {
    try { await _api.dio.post('/auth/logout'); } finally { await _storage.clearAll(); }
  }
}
