class Task {
  const Task({
    required this.id,
    required this.title,
    this.dueDate,
    this.done = false,
  });

  final String id;
  final String title;
  final DateTime? dueDate;
  final bool done;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'dueDate': dueDate?.toIso8601String(),
      'done': done,
    };
  }

  factory Task.fromMap(Map<dynamic, dynamic> map) {
    return Task(
      id: map['id'] as String,
      title: map['title'] as String,
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate'] as String) : null,
      done: map['done'] as bool,
    );
  }

  Task copyWith({
    String? title,
    DateTime? dueDate,
    bool? done,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      done: done ?? this.done,
    );
  }
}

