import 'package:focus_leveling/data/database/database_helper.dart';
import '../models/todo.dart';
import '../../domain/logic/priority_calculator.dart';

class TaskRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // Get all tasks + sort by priority score
  Future<List<Todo>> getPrioritizedTasks() async {
    final db = await _db.database;
    final result = await db.query('todos');
    final tasks = result.map((m) => Todo.fromMap(m)).toList();

    // Sort by calculated priority score
    tasks.sort((a, b) {
      final scoreA = PriorityCalculator.calculatePriorityScore(a);
      final scoreB = PriorityCalculator.calculatePriorityScore(b);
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

// Update task difficulty and estimated time
  Future<void> updateTask(int id, {int? difficulty, int? estimatedTime}) async {
    final db = await _db.database;
    final updates = <String, dynamic>{};

    if (difficulty != null) {
      updates['difficulty'] = difficulty.clamp(1, 5);
    }
    if (estimatedTime != null) {
      updates['estimated_time'] = estimatedTime;
    }

    if (updates.isNotEmpty) {
      await db.update(
        'todos',
        updates,
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }
}