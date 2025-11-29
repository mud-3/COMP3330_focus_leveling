/// Task Repository
///
/// Handles all database operations for tasks/todos.
/// Implements task prioritization algorithm and CRUD operations.
///
/// **Key Features**:
/// - Intelligent task prioritization based on deadline, difficulty, and time pressure
/// - Task CRUD operations
/// - Task completion tracking
/// - Integration with categories and bosses
///
/// **Priority Score Algorithm**:
/// - Deadline urgency: 0-100 points (overdue=100, <24h=80, <72h=50, >72h=20)
/// - Difficulty: 10-30 points (difficulty × 10)
/// - Time pressure: +30 points if estimated time > 80% of time remaining
import 'package:focus_leveling/data/database/database_helper.dart';
import '../models/todo.dart';

class TaskRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // Get all tasks + sort by priority score
  Future<List<Todo>> getPrioritizedTasks() async {
    final db = await _db.database;
    // JOIN with categories and bosses to get names
    final result = await db.rawQuery('''
      SELECT t.*, 
             c.name as category_name, c.color as category_color, c.icon as category_icon,
             b.name as boss_name, b.icon_path as boss_icon_path
      FROM todos t
      LEFT JOIN categories c ON t.category_id = c.id
      LEFT JOIN bosses b ON t.boss_id = b.id
    ''');
    final tasks = result.map((m) => Todo.fromMap(m)).toList();

    // Sort by calculated priority score
    tasks.sort((a, b) {
      final scoreA = _calculatePriorityScore(a);
      final scoreB = _calculatePriorityScore(b);
      return scoreB.compareTo(scoreA); // Higher score = first
    });

    return tasks;
  }

  // Add a new task
  Future<int> addTask(Todo todo) async {
    return await _db.addTodo(todo);
  }

  // Delete a task
  Future<int> deleteTask(int id) async {
    return await _db.deleteTodo(id);
  }

  // Priority Score = Deadline urgency + Difficulty + Time pressure
  double _calculatePriorityScore(Todo task) {
    double score = 0.0;

    // 1. Deadline urgency (0–100)
    if (task.deadline != null) {
      final hoursLeft = task.deadline!.difference(DateTime.now()).inHours;
      if (hoursLeft <= 0) {
        score += 100; // Overdue
      } else if (hoursLeft <= 24) {
        score += 80;
      } else if (hoursLeft <= 72) {
        score += 50;
      } else {
        score += 20;
      }
    }

    // 2. Difficulty (1–3 → 10–30)
    score += task.difficulty * 10;

    // 3. Time pressure (long task = higher priority if deadline near)
    if (task.deadline != null && task.estimatedTime > 0) {
      final hoursLeft = task.deadline!.difference(DateTime.now()).inHours;
      if (hoursLeft > 0 && task.estimatedTime / 60 > hoursLeft * 0.8) {
        score += 30; // Too long for time left
      }
    }

    return score;
  }

  // Mark task complete
  Future<void> completeTask(int id) async {
    final db = await _db.database;
    await db.update(
      'todos',
      {'completed': 1, 'completed_date': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Set the completed flag for a task explicitly. When [completed] is false,
  /// this will also clear the completed_date.
  Future<void> setTaskCompleted(int id, bool completed) async {
    final db = await _db.database;
    await db.update(
      'todos',
      {
        'completed': completed ? 1 : 0,
        'completed_date': completed ? DateTime.now().toIso8601String() : null,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertTask(Todo task) async {
    final db = await _db.database;
    return await db.insert('todos', task.toMap());
  }

  // Update task difficulty and estimated time
  Future<void> updateTask(
    int id, {
    String? title,
    int? difficulty,
    int? estimatedTime,
    int? categoryId,
    String? bossId,
    DateTime? deadline,
  }) async {
    final db = await _db.database;
    final updates = <String, dynamic>{};

    if (title != null && title.isNotEmpty) {
      updates['title'] = title;
    }
    if (difficulty != null) {
      updates['difficulty'] = difficulty.clamp(1, 3);
    }
    if (estimatedTime != null) {
      updates['estimated_time'] = estimatedTime;
    }
    if (categoryId != null) {
      updates['category_id'] = categoryId;
    }
    if (bossId != null) {
      updates['boss_id'] = bossId;
    }
    if (deadline != null) {
      updates['deadline'] = deadline.millisecondsSinceEpoch;
    }

    if (updates.isNotEmpty) {
      await db.update('todos', updates, where: 'id = ?', whereArgs: [id]);
    }
  }
}
