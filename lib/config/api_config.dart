class ApiConfig {
  // USB debugging ke zariye local backend ka URL
  // USB ke liye loopback rakho, deployment par build mein HTTPS URL do.
  static const String baseUrl = String.fromEnvironment(
    'HUMRAH_API_URL',
    defaultValue: 'http://127.0.0.1:5275',
  );
}
