import 'package:flutter/foundation.dart';

import '../model/trip_reminder.dart';
import '../../../core/services/notification_service.dart';

class RemindersProvider extends ChangeNotifier {
  RemindersProvider({required List<TripReminder> initialReminders, this.onChanged}) : _reminders = List.of(initialReminders) {
    NotificationService.scheduleReminders(_reminders);
  }

  final void Function(List<TripReminder>)? onChanged;
  final List<TripReminder> _reminders;

  List<TripReminder> get reminders => List.unmodifiable(_reminders);

  void addReminder(TripReminder reminder) {
    _reminders.add(reminder);
    _emit();
  }

  void toggleDone(int index) {
    _reminders[index] = _reminders[index].copyWith(done: !_reminders[index].done);
    _emit();
  }

  void removeAt(int index) {
    _reminders.removeAt(index);
    _emit();
  }

  void _emit() {
    NotificationService.scheduleReminders(_reminders);
    onChanged?.call(List.unmodifiable(_reminders));
    notifyListeners();
  }
}
