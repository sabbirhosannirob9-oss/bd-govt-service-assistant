import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

class PushNotificationService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<void> triggerPushNotification({
    required String notificationType,
    required String title,
    required String body,
    String? deviceToken,
  }) async {
    if (!AppConfig.notificationTypes.contains(notificationType)) {
      throw ArgumentError('অজানা নোটিফিকেশন ধরন: $notificationType');
    }

    await _client.functions.invoke(
      AppConfig.fcmPushEdgeFunction,
      body: {
        'user_id': _client.auth.currentUser?.id,
        'notification_type': notificationType,
        'title': title,
        'body': body,
        'device_token': deviceToken,
      },
    );
  }
}
