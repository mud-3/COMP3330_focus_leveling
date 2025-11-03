class Todo {
  final int? id;
  final String title;
  final bool completed;
  final int priority; // 1–3
  final int estimatedTime; // in minutes
  final DateTime? completedDate;

  Todo({
    this.id,
    required this.title,
    this.completed = false,
    this.priority = 1,
    this.estimatedTime = 30,
    this.completedDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'completed': completed ? 1 : 0,
      'priority': priority,
      'estimated_time': estimatedTime,
      'completed_date': completedDate?.toIso8601String(),
    };
  }

  static Todo fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      completed: map['completed'] == 1,
      priority: map['priority'],
      estimatedTime: map['estimated_time'],
      completedDate: map['completed_date'] != null
          ? DateTime.parse(map['completed_date'])
          : null,
    );
  }
}
