abstract class Environment {
  static const String apiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue:
        '5dce19710a5e26ab8b7b8986cb3c49e58C291791B7F0A7AEB8AFBFCEED7DC03BC48FF5F8',
  );

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://hst-api.wialon.com/wialon/ajax.html',
  );
}
