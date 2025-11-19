import 'package:flutter/material.dart';
import 'package:focus_leveling/data/models/todo.dart';
import 'package:focus_leveling/data/repository/task_repository.dart';
import 'package:focus_leveling/viewmodels/user_viewmodel.dart';

/// ViewModel class for managing the state and logic of the Todo list.
/// This class extends `ChangeNotifier` to notify listeners about state changes.
class TodoListViewModel extends ChangeNotifier {
  /// List of Todo items.
  List<Todo> todos = [];

  /// Controller for the title input field.
  final TextEditingController titleController = TextEditingController();

  /// Controller for the time input field.
  final TextEditingController timeController = TextEditingController();

  /// Controller for the subject input field (optional).
  final TextEditingController subjectController = TextEditingController();

  /// Controller for the deadline input field (optional, as string).
  final TextEditingController deadlineController = TextEditingController();

  /// Priority level for a new Todo item. Defaults to 1.
  int priority = 1;

  /// Difficulty level for a new Todo item. Defaults to 3.
  int difficulty = 3;

  /// UserViewModel instance to manage user-related actions like adding XP.
  UserViewModel? userViewModel;

  /// TaskRepository instance for all task operations.
  final TaskRepository _taskRepository = TaskRepository();

  /// Constructor that initializes the ViewModel and loads the Todo list.
  TodoListViewModel({this.userViewModel}) {
    loadTodos();
  }

  /// Loads the list of Todo items from the repository, prioritized and filtered.
  /// Updates the `todos` list and notifies listeners.
  Future<void> loadTodos() async {
    final loaded = await _taskRepository.getPrioritizedTasks();
    // Show all tasks, including completed ones, so we can render them differently
    todos = loaded;
    notifyListeners();
  }

  /// Adds a new Todo item using the repository.
  /// Clears the input fields and resets the priority/difficulty after adding.
  /// Reloads the Todo list and notifies listeners.
  Future<void> addTodo() async {
    if (titleController.text.isEmpty) return;
    final estTime = int.tryParse(timeController.text) ?? 30;
    final subject = subjectController.text.isNotEmpty ? subjectController.text : null;
    DateTime? deadline;
    if (deadlineController.text.isNotEmpty) {
      try {
        deadline = DateTime.parse(deadlineController.text);
      } catch (_) {
        deadline = null;
      }
    }
    final todo = Todo(
      title: titleController.text,
      subject: subject,
      priority: priority,
      difficulty: difficulty,
      estimatedTime: estTime,
      deadline: deadline,
    );
    await _taskRepository.addTask(todo);
    titleController.clear();
    timeController.clear();
    subjectController.clear();
    deadlineController.clear();
    priority = 1;
    difficulty = 3;
    await loadTodos();
  }

  /// Adds a new Todo item with all details from the modal sheet.
  Future<void> addTodoWithDetails({
    required String title,
    int? difficulty,
    int? estimatedTime,
    String? subject,
    DateTime? deadline,
  }) async {
    if (title.isEmpty) return;
    final todo = Todo(
      title: title,
      subject: subject,
      priority: 1, // You can add a priority selector if needed
      difficulty: difficulty ?? 2,
      estimatedTime: estimatedTime ?? 30,
      deadline: deadline,
    );
    await _taskRepository.addTask(todo);
    titleController.clear();
    timeController.clear();
    subjectController.clear();
    deadlineController.clear();
    priority = 1;
    this.difficulty = 3;
    await loadTodos();
  }

  /// Marks a Todo as completed using the repository, awards XP, and updates the list.
  Future<void> completeTodo(Todo todo) async {
    if (todo.completed) return;
    await _taskRepository.completeTask(todo.id!);
    if (userViewModel != null) {
      await userViewModel!.addXP(todo.difficulty, todo.estimatedTime);
    }
    await loadTodos();
  }

  /// Deletes a Todo item from the database and updates the list.
  Future<void> deleteTodo(int id) async {
    await _taskRepository.deleteTask(id);
    await loadTodos();
  }

  /// Updates an existing Todo item using the repository.
  /// Only the fields provided will be updated.
  Future<void> updateTodo({
    required int id,
    int? difficulty,
    int? estimatedTime,
  }) async {
    await _taskRepository.updateTask(
      id,
      difficulty: difficulty,
      estimatedTime: estimatedTime,
    );
    await loadTodos();
  }

  /// Toggle a Todo's completed state. If it is completed, mark it as not completed;
  /// if it is not completed, mark it as completed and award XP.
  Future<void> toggleTodo(Todo todo) async {
    if (todo.completed) {
      // Uncomplete task
      await _taskRepository.setTaskCompleted(todo.id!, false);
    } else {
      // Complete task and award XP
      await _taskRepository.completeTask(todo.id!);
      if (userViewModel != null) {
        await userViewModel!.addXP(todo.difficulty, todo.estimatedTime);
      }
    }
    await loadTodos();
  }
}
