import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:rattha/l10n/app_localizations_en.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Schedules the single daily local reminder. The body is intentionally generic:
/// cards can be reviewed or become due between scheduling and delivery.
class ReminderService {
  ReminderService({FlutterLocalNotificationsPlugin? notifications})
    : _notifications = notifications ?? FlutterLocalNotificationsPlugin();

  static const notificationId = 1200;
  static const channelId = 'daily_review_reminder';
  final FlutterLocalNotificationsPlugin _notifications;
  Future<void>? _initialization;

  Future<void> reschedule(SettingsSnapshot settings, {DateTime? now}) async {
    await _initialize();
    if (!settings.remindersEnabled) {
      await _notifications.cancel(id: notificationId);
      return;
    }
    final match = RegExp(r'^(\d{1,2}):(\d{2})$')
        .firstMatch(settings.reminderTime);
    if (match == null) throw const FormatException('Invalid reminder time.');
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) {
      throw const FormatException('Invalid reminder time.');
    }
    final localNow = tz.TZDateTime.from(now ?? DateTime.now(), tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      localNow.year,
      localNow.month,
      localNow.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(localNow)) {
      scheduled = tz.TZDateTime(
        tz.local,
        localNow.year,
        localNow.month,
        localNow.day + 1,
        hour,
        minute,
      );
    }
    await _notifications.cancel(id: notificationId);
    await _notifications.zonedSchedule(
      id: notificationId,
      title: AppLocalizationsEn().appName,
      body: AppLocalizationsEn().settingsReminderNotification,
      scheduledDate: scheduled,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          AppLocalizationsEn().settingsReminderChannelName,
          channelDescription: AppLocalizationsEn().settingsReminderChannel,
          icon: 'ic_stat_rattha',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _initialize() => _initialization ??= _initializeOnce();

  Future<void> _initializeOnce() async {
    tz_data.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezone.identifier));
    await _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_rattha'),
      ),
    );
  }
}
