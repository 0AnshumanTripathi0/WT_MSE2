class ChecklistItem {
  final String title;
  final bool done;

  const ChecklistItem({required this.title, this.done = false});

  ChecklistItem copyWith({String? title, bool? done}) {
    return ChecklistItem(title: title ?? this.title, done: done ?? this.done);
  }

  Map<String, dynamic> toJson() => {'title': title, 'done': done};

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        title: json['title'] as String,
        done: json['done'] as bool? ?? false,
      );
}
