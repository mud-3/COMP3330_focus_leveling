class Todo {
  final int? id;
  final String title;
  final String? subject;          // NEW: for analytics
  final int priority;             // 1=Low, 2=Medium, 3=High
  final int difficulty;           // 1–5 (RPG difficulty)
  final int estimatedTime;        // minutes
  final DateTime? deadline;       // NEW: due date
  final bool completed;
  final DateTime? completedDate;

  Todo({
    this.id,
    required this.title,
    this.subject,
    this.priority = 2,
    this.difficulty = 3,
    this.estimatedTime = 30,
    this.deadline,
    this.completed = false,
    this.completedDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'priority': priority,
      'difficulty': difficulty,
      'estimated_time': estimatedTime,
      'deadline': deadline?.millisecondsSinceEpoch,
      'completed': completed ? 1 : 0,
      'completed_date': completedDate?.toIso8601String(),
    };
  }

  static Todo fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      subject: map['subject'],
      priority: map['priority'] ?? 2,
      difficulty: map['difficulty'] ?? 3,
      estimatedTime: map['estimated_time'] ?? 30,
      deadline: map['deadline'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['deadline'])
          : null,
      completed: map['completed'] == 1,
      completedDate: map['completed_date'] != null
          ? DateTime.parse(map['completed_date'])
          : null,
    );
  }

  // Helper: Copy with updates
  Todo copyWith({
    int? id,
    String? title,
    String? subject,
    int? priority,
    int? difficulty,
    int? estimatedTime,
    DateTime? deadline,
    bool? completed,
    DateTime? completedDate,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      priority: priority ?? this.priority,
      difficulty: difficulty ?? this.difficulty,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      deadline: deadline ?? this.deadline,
      completed: completed ?? this.completed,
      completedDate: completedDate ?? this.completedDate,
    );
  }
}