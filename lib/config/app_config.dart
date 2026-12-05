class AppConfig {
  // ১. Supabase — Database & Backend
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

  // ২. Firebase — Push Notification
  static const String firebaseProjectName = 'prism-3dad7';
  static const String androidPackageName = 'com.prism.intelligence';
  static const String fcmSenderId = '1023089072652';
  static const String fcmAndroidAppId = '1:1023089072652:android:965580994eedd6c16eac29';
  static const String fcmPushEdgeFunction = 'prism-send-push';
  static const String notificationSoundPath = 'app/src/main/res/raw/prism_notify.wav';

  // ৩. Cloudinary — Image Hosting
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

  // ৪. Notification-এর ধরন
  static const List<String> notificationTypes = [
    'New Message',
    'Connection Request',
    'Connection Accepted',
    'New Interaction',
    'Online Activity',
    'Security Alert',
    'System Notification',
  ];
}
