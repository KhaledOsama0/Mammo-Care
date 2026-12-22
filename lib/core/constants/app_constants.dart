abstract class AppConstants {
  // App Info
  static const String appName = 'Mammo Care';
  static const String appVersion = '1.0.0';

  // Supabase Tables
  static const String profilesTable = 'profiles';
  static const String analysesTable = 'analyses';
  static const String analysisFilesTable = 'analysis_files';

  // Supabase Storage Buckets
  static const String medicalFilesBucket = 'medical-files';

  // Upload & Storage Limits (aligned with medical-files bucket: 50 MiB, any format)
  static const int maxUploadFileBytes = 50 * 1024 * 1024;
  static const int signedUrlExpirySeconds = 3600;

  // AI Integration (supplied via --dart-define-from-file=.env.json)
  static const String aiApiBaseUrl = String.fromEnvironment(
    'AI_API_URL',
    defaultValue: '',
  );
  static const String aiPredictEndpoint = String.fromEnvironment(
    'AI_PREDICT_ENDPOINT',
    defaultValue: '/predict',
  );
  static const bool useMockAi = bool.fromEnvironment(
    'USE_MOCK_AI',
    defaultValue: false,
  );

  // Shared Preferences Keys
  static const String localeKey = 'app_locale';
  static const String themeKey = 'app_theme';
  static const String onboardingKey = 'onboarding_done';
  static const String lastEmailKey = 'last_user_email';
}
