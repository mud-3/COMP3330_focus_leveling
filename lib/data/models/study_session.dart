/// Study Session Model
///
/// Represents a work/study session tracked by the app.
///
/// **Persistent Fields**:
/// - [id]: Unique session identifier
/// - [todoId]: Optional reference to associated task
/// - [categoryId]: Reference to category
/// - [sessionName]: Custom name for the session
/// - [startTime]: When the session began
/// - [endTime]: When the session ended (null if ongoing)
/// - [duration]: Session length in minutes
/// - [xpEarned]: Experience points earned from this session
///
/// **Transient Fields** (from database joins):
/// - [categoryName], [categoryColor]: Category details
/// - [todoTitle]: Associated task title
class StudySession {
  final int? id;
  final int? todoId;
  final int? categoryId;
  final String? sessionName;
  final String? categoryName;
  final int? categoryColor;
  final String? todoTitle;
  final DateTime startTime;
  final DateTime? endTime;
  final int duration;
  final int xpEarned;

  StudySession({
    this.id,
    this.todoId,
    this.categoryId,
    this.sessionName,
    this.categoryName,
    this.categoryColor,
    this.todoTitle,
    required this.startTime,
    this.endTime,
    this.duration = 0,
    this.xpEarned = 0,
  });

  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      id: map['id'],
      todoId: map['todo_id'],
      categoryId: map['category_id'],
      sessionName: map['session_name'],
      categoryName: map['category_name'], // Needs JOIN
      categoryColor: map['category_color'], // Needs JOIN
      todoTitle: map['todo_title'], // Needs JOIN
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time']),
      endTime: map['end_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['end_time'])
          : null,
      duration: map['duration'] ?? 0,
      xpEarned: map['xp_earned'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'todo_id': todoId,
      'category_id': categoryId,
      'session_name': sessionName,
      'start_time': startTime.millisecondsSinceEpoch,
      'end_time': endTime?.millisecondsSinceEpoch,
      'duration': duration,
      'xp_earned': xpEarned,
    };
  }

  StudySession copyWith({
    int? id,
    int? todoId,
    int? categoryId,
    String? sessionName,
    String? categoryName,
    int? categoryColor,
    String? todoTitle,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    int? xpEarned,
  }) {
    return StudySession(
      id: id ?? this.id,
      todoId: todoId ?? this.todoId,
      categoryId: categoryId ?? this.categoryId,
      sessionName: sessionName ?? this.sessionName,
      categoryName: categoryName ?? this.categoryName,
      categoryColor: categoryColor ?? this.categoryColor,
      todoTitle: todoTitle ?? this.todoTitle,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      xpEarned: xpEarned ?? this.xpEarned,
    );
  }
}
