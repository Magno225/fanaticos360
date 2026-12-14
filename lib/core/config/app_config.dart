class AppConfig {
  AppConfig._();
  static const demoAccessToken = String.fromEnvironment(
    'DEMO_ACCESS_TOKEN',
    defaultValue: '',
  );
  static const backendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'https://fanaticos360-backend.alejocc-magno2005.workers.dev',
  );
  static const realDataEnabled = bool.fromEnvironment(
    'REAL_DATA',
    defaultValue: false,
  );
}
