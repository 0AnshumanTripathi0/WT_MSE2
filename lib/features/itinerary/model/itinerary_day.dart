class ItineraryDay {
  final int dayNumber;
  final String title;
  final List<String> activities;

  const ItineraryDay({
    required this.dayNumber,
    required this.title,
    required this.activities,
  });

  ItineraryDay copyWith({int? dayNumber, String? title, List<String>? activities}) {
    return ItineraryDay(
      dayNumber: dayNumber ?? this.dayNumber,
      title: title ?? this.title,
      activities: activities ?? this.activities,
    );
  }

  Map<String, dynamic> toJson() => {
        'dayNumber': dayNumber,
        'title': title,
        'activities': activities,
      };

  factory ItineraryDay.fromJson(Map<String, dynamic> json) => ItineraryDay(
        dayNumber: (json['dayNumber'] as num).toInt(),
        title: json['title'] as String,
        activities: (json['activities'] as List<dynamic>).map((e) => e.toString()).toList(),
      );
}
