class AppConfig {
  static const String supabaseProjectId = String.fromEnvironment(
    'SUPABASE_PROJECT_ID',
    defaultValue: 'tmqmpqkbgwileouiglpi',
  );
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://tmqmpqkbgwileouiglpi.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_73k9ir1Kss7rTRAJytDEWA_GYrhqMas',
  );
  static const String cloudinaryCloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'awxusvtg',
  );
  static const String cloudinaryUploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'prism_unsigned',
  );
  static const String cloudinaryFolder = String.fromEnvironment(
    'CLOUDINARY_FOLDER',
    defaultValue: 'prism',
  );
  static const String cloudinaryUploadEndpoint =
      'https://api.cloudinary.com/v1_1/$cloudinaryCloudName/image/upload';
}
