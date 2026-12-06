/// Values passed at build time with --dart-define.
abstract final class AppConfig {
  static const gatewayUrl = String.fromEnvironment(
    'AI_GATEWAY_URL',
    defaultValue: 'http://10.0.2.2:8787',
  );
  static const accessKey = String.fromEnvironment('APP_ACCESS_KEY');

  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        if (accessKey.isNotEmpty) 'x-api-key': accessKey,
      };
}
