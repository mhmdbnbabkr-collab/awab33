import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../storage/secure_session_storage.dart';

/// Shared API client. Access tokens are attached automatically and a 401
/// triggers a single refresh-token rotation before the original request retries.
class NexusApiClient {
  NexusApiClient(this._session) {
    dio = Dio(_options());
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _session.readAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        if (error.response?.statusCode != 401 ||
            request.extra['nexus_retried'] == true ||
            request.path.endsWith('/auth/refresh') ||
            request.path.endsWith('/auth/login') ||
            request.path.endsWith('/auth/register')) {
          handler.next(error);
          return;
        }
        try {
          final refreshToken = await _session.readRefreshToken();
          if (refreshToken == null || refreshToken.isEmpty) {
            handler.next(error);
            return;
          }
          final refreshClient = Dio(_options());
          final response = await refreshClient.post('/auth/refresh', data: {
            'refreshToken': refreshToken,
          });
          final payload = Map<String, dynamic>.from(response.data as Map);
          // Refresh endpoint returns a flat token payload by contract.
          final access = payload['accessToken'];
          final refresh = payload['refreshToken'];
          if (access is! String || refresh is! String) {
            throw const FormatException('Invalid refresh response');
          }
          await _session.saveAccessToken(access);
          await _session.saveRefreshToken(refresh);
          final device = payload['device'];
          if (device is Map && device['id'] is String) {
            await _session.saveDeviceId(device['id'] as String);
          }
          request.extra['nexus_retried'] = true;
          request.headers['Authorization'] = 'Bearer $access';
          final retry = await dio.fetch<dynamic>(request);
          handler.resolve(retry);
        } on DioException catch (refreshError) {
          if (refreshError.response?.statusCode == 401 ||
              refreshError.response?.statusCode == 403) {
            await _session.clearAll();
          }
          handler.next(error);
        } catch (_) {
          handler.next(error);
        }
      },
    ));
  }

  final SecureSessionStorage _session;
  late final Dio dio;

  BaseOptions _options() => BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
}
