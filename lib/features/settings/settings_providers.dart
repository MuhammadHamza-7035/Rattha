import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/features/settings/data/reminder_service.dart';

final reminderServiceProvider = Provider<ReminderService>((ref) {
  return ReminderService();
});
