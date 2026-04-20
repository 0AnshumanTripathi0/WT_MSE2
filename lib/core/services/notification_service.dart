import 'dart:async';
import 'dart:html' as html;

import '../../features/reminders/model/trip_reminder.dart';

class NotificationService {
  NotificationService._();

  static bool _permissionRequested = false;
  static final Map<String, Timer> _timers = {};

  static Future<void> requestPermission() async {
    if (_permissionRequested) return;
    _permissionRequested = true;
    try {
      await html.Notification.requestPermission();
    } catch (_) {
      // Ignore browser support issues.
    }
  }

  static void scheduleReminders(List<TripReminder> reminders) {
    final now = DateTime.now();

    for (final reminder in reminders) {
      _timers.remove(reminder.id)?.cancel();

      if (reminder.done) continue;

      final delay = reminder.dueAt.difference(now);
      if (delay.isNegative) {
        _show(reminder.title, 'Reminder is due now');
        continue;
      }

      _timers[reminder.id] = Timer(delay, () {
        _show(reminder.title, 'Trip reminder');
      });
    }
  }

  static void _show(String title, String body) {
    try {
      html.Notification(title, body: body);
    } catch (_) {
      // Ignore if browser blocks notifications.
    }
  }
}
