import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rattha/features/onboarding/domain/services/notification_permission_service.dart';

/// Requests `POST_NOTIFICATIONS` through the notifications plugin.
///
/// Only Android is shipped in v1, so other platforms report `false` without
/// invoking a channel. Scheduling the reminder itself arrives in P12.
class LocalNotificationPermissionService
    implements NotificationPermissionService {
  const LocalNotificationPermissionService();

  @override
  Future<bool> requestPermission() async {
    try {
      final android = FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) {
        return false;
      }
      return await android.requestNotificationsPermission() ?? false;
    } on Object {
      return false;
    }
  }
}
