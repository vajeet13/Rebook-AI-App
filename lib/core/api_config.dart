/// Production API host (matches Postman environment).
///
/// Override at build/run time: `--dart-define=API_BASE_URL=https://...`
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://trebook-ai-api-1035500589683.asia-south1.run.app',
);
