abstract final class AppConfig {
  /// Override with --dart-define=API_BASE_URL=https://your-backend.example.
  /// Android emulators reach a local backend through 10.0.2.2.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');
}
