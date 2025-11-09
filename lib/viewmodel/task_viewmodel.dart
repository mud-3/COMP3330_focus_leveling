import 'package:flutter/material.dart';
import '../data/local/database/database_helper.dart';
import '../data/local/model/todo.dart';

/// ViewModel class for managing the state and logic of the Todo list.
/// This class extends `ChangeNotifier` to notify listeners about state changes.
class TodoListViewModel extends ChangeNotifier {
  /// List of Todo items.
  List<Todo> todos = [];

  /// Controller for the title input field.
  final TextEditingController titleController = TextEditingController();

  /// Controller for the time input field.
  final TextEditingController timeController = TextEditingController();

  /// Priority level for a new Todo item. Defaults to 1.
  int priority = 1;

  /// Constructor that initializes the ViewModel and loads the Todo list.
  TodoListViewModel() {
    loadTodos();
  }

  /// Loads the list of Todo items from the database.
  /// Updates the `todos` list and notifies listeners.
  Future<void> loadTodos() async {
    final loaded = await DatabaseHelper.instance.getTodos();
    todos = loaded;
    notifyListeners();
  }

  /// Adds a new Todo item to the database.
  /// Clears the input fields and resets the priority after adding.
  /// Reloads the Todo list and notifies listeners.
  Future<void> addTodo() async {
    if (titleController.text.isEmpty) return;

    final estTime = int.tryParse(timeController.text) ?? 30;

    await DatabaseHelper.instance.addTodo(
      Todo(
        title: titleController.text,
        priority: priority,
        estimatedTime: estTime,
      ),
    );

    titleController.clear();
    timeController.clear();
    priority = 1;

    await loadTodos();
  }

  /// Toggles the completion status of a Todo item.
  /// Updates the `completed` status and `completedDate` in the database.
  /// Reloads the Todo list and notifies listeners.
  ///
  /// - Parameter todo: The Todo item to toggle.
  Future<void> toggleTodo(Todo todo) async {
    await DatabaseHelper.instance.updateTodo(
      Todo(
        id: todo.id,
        title: todo.title,
        completed: !todo.completed,
        priority: todo.priority,
        estimatedTime: todo.estimatedTime,
        completedDate: !todo.completed ? DateTime.now() : null,
      ),
    );
    await loadTodos();
  }

  /// Deletes a Todo item from the database.
  /// Reloads the Todo list and notifies listeners.
  ///
  /// - Parameter id: The ID of the Todo item to delete.
  Future<void> deleteTodo(int id) async {
    await DatabaseHelper.instance.deleteTodo(id);
    await loadTodos();
  }
}
