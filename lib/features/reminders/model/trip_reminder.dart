class TripReminder {
  final String id;
  final String title;
  final DateTime dueAt;
  final bool done;

  const TripReminder({
    required this.id,
    required this.title,
    required this.dueAt,
    required this.done,
  });

  TripReminder copyWith({String? id, String? title, DateTime? dueAt, bool? done}) {
    return TripReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      dueAt: dueAt ?? this.dueAt,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dueAt': dueAt.toIso8601String(),
        'done': done,
      };

  factory TripReminder.fromJson(Map<String, dynamic> json) => TripReminder(
        id: json['id'] as String,
        title: json['title'] as String,
        dueAt: DateTime.parse(json['dueAt'] as String),
        done: json['done'] as bool? ?? false,
      );
}
