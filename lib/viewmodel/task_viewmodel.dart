import 'package:flutter/material.dart';
import '../model/database_helper.dart';
import '../model/todo.dart';

class TodoListViewModel extends ChangeNotifier {
  List<Todo> todos = [];

  final TextEditingController titleController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  int priority = 1;

  TodoListViewModel() {
    loadTodos();
  }

  Future<void> loadTodos() async {
    final loaded = await DatabaseHelper.instance.getTodos();
    todos = loaded;
    notifyListeners();
  }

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

  Future<void> deleteTodo(int id) async {
    await DatabaseHelper.instance.deleteTodo(id);
    await loadTodos();
  }
}
