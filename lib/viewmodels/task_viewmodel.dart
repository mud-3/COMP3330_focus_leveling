import 'package:flutter/material.dart';
import 'package:focus_leveling/data/models/todo.dart';
import 'package:focus_leveling/data/repository/task_repository.dart';
import 'package:focus_leveling/viewmodels/user_viewmodel.dart';
import 'package:focus_leveling/data/models/category.dart';
import 'package:focus_leveling/data/repository/category_repository.dart';

/// Task ViewModel
///
/// Manages task/quests list state and operations.
/// Handles task CRUD, prioritization, category assignment, and completion tracking.
///
/// **Key Responsibilities**:
/// - Task list management with priority-based sorting
/// - Task creation, editing, and deletion
/// - Task completion/incompletion toggling
/// - Category assignment for tasks
/// - Integration with UserViewModel for XP rewards
///
/// **Task Prioritization**:
/// Tasks are automatically sorted by priority score calculated from:
/// - Deadline urgency
/// - Difficulty level
/// - Time pressure
///
/// **Completion Behavior**:
/// - Completed tasks are marked with strikethrough
/// - Completed tasks move to bottom of list
/// - Clicking toggles between completed/uncompleted states
class TodoListViewModel extends ChangeNotifier {
  /// List of Todo items.
  List<Todo> todos = [];

  /// List of available categories.
  List<Category> categories = [];

  /// Controller for the title input field.
  final TextEditingController titleController = TextEditingController();

  /// Controller for the time input field.
  final TextEditingController timeController = TextEditingController();

  /// Selected category ID for new task.
  int? selectedCategoryId;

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
  final CategoryRepository _categoryRepository = CategoryRepository();

  /// Constructor that initializes the ViewModel and loads the Todo list.
  TodoListViewModel({this.userViewModel}) {
    loadTodos();
    loadCategories();
  }

  /// Loads the list of Todo items from the repository, prioritized and filtered.
  /// Updates the `todos` list and notifies listeners.
  Future<void> loadTodos() async {
    final loaded = await _taskRepository.getPrioritizedTasks();
    // Show all tasks, including completed ones, so we can render them differently
    todos = loaded;
    notifyListeners();
  }

  /// Loads available categories.
  Future<void> loadCategories() async {
    categories = await _categoryRepository.getCategories();
    notifyListeners();
  }

  /// Adds a new Todo item using the repository.
  /// Clears the input fields and resets the priority/difficulty after adding.
  /// Reloads the Todo list and notifies listeners.
  Future<void> addTodo() async {
    if (titleController.text.isEmpty) return;
    final estTime = int.tryParse(timeController.text) ?? 30;
    DateTime? deadline;
    if (deadlineController.text.isNotEmpty) {
      try {
        deadline = DateTime.parse(deadlineController.text);
      } catch (_) {
        deadline = null;
      }
    }

    // Default to first category if none selected
    if (selectedCategoryId == null && categories.isNotEmpty) {
      selectedCategoryId = categories.first.id;
    }

    final todo = Todo(
      title: titleController.text,
      categoryId: selectedCategoryId,
      priority: priority,
      difficulty: difficulty,
      estimatedTime: estTime,
      deadline: deadline,
    );
    await _taskRepository.addTask(todo);
    titleController.clear();
    timeController.clear();
    selectedCategoryId = null;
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
    int? categoryId,
    String? bossId,
    DateTime? deadline,
  }) async {
    if (title.isEmpty) return;
    final todo = Todo(
      title: title,
      categoryId: categoryId,
      bossId: bossId,
      priority: 1, // You can add a priority selector if needed
      difficulty: difficulty ?? 2,
      estimatedTime: estimatedTime ?? 30,
      deadline: deadline,
    );
    await _taskRepository.addTask(todo);
    titleController.clear();
    timeController.clear();
    selectedCategoryId = null;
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
      // Also add XP to category
      if (todo.categoryId != null) {
        await userViewModel!.addCategoryXP(
          todo.categoryId!,
          todo.difficulty,
          todo.estimatedTime,
        );
      }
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
    String? title,
    int? difficulty,
    int? estimatedTime,
    int? categoryId,
    String? bossId,
    DateTime? deadline,
  }) async {
    await _taskRepository.updateTask(
      id,
      title: title,
      difficulty: difficulty,
      estimatedTime: estimatedTime,
      categoryId: categoryId,
      bossId: bossId,
      deadline: deadline,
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
        if (todo.categoryId != null) {
          await userViewModel!.addCategoryXP(
            todo.categoryId!,
            todo.difficulty,
            todo.estimatedTime,
          );
        }
      }
    }
    await loadTodos();
  }
}
