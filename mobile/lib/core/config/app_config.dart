class AppConfig {
  AppConfig._();

  // Override at build time, e.g. --dart-define=API_BASE_URL=http://192.168.1.10:3000/api/v1
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api/v1',
  );
}
