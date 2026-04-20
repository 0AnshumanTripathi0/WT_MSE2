import 'package:flutter/foundation.dart';

import '../model/itinerary_day.dart';

class ItineraryProvider extends ChangeNotifier {
  ItineraryProvider({required List<ItineraryDay> initialDays, this.onChanged}) : _days = List.of(initialDays);

  final void Function(List<ItineraryDay>)? onChanged;
  final List<ItineraryDay> _days;

  List<ItineraryDay> get days => List.unmodifiable(_days);

  void addDay({required String title, required List<String> activities}) {
    _days.add(ItineraryDay(dayNumber: _days.length + 1, title: title, activities: activities));
    _emit();
  }

  void addActivity(int index, String activity) {
    final day = _days[index];
    _days[index] = day.copyWith(activities: [...day.activities, activity]);
    _emit();
  }

  void removeDay(int index) {
    _days.removeAt(index);
    for (var i = 0; i < _days.length; i++) {
      _days[i] = _days[i].copyWith(dayNumber: i + 1);
    }
    _emit();
  }

  void removeActivity(int dayIndex, int activityIndex) {
    final day = _days[dayIndex];
    final list = [...day.activities]..removeAt(activityIndex);
    _days[dayIndex] = day.copyWith(activities: list);
    _emit();
  }

  void _emit() {
    onChanged?.call(List.unmodifiable(_days));
    notifyListeners();
  }
}
