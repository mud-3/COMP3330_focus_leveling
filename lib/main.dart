import 'package:flutter/material.dart';
import 'data/local/database/database_helper.dart';
import 'data/local/model/todo.dart';
import 'data/local/view/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Test DB
  final dbHelper = DatabaseHelper.instance;
  final db = await dbHelper.database;
  print("Database ready!");

  // Test: Insert a todo
  final testTodo = Todo(
    title: "Finish COMP3330 Project",
    subject: "Software Engineering",
    priority: 3,
    difficulty: 5,
    estimatedTime: 120,
    deadline: DateTime.now().add(Duration(days: 3)),
  );

  final id = await DatabaseHelper.instance.addTodo(testTodo);
  print("Added Todo ID: $id");
}

class FocusLevelingApp extends StatelessWidget {
  const FocusLevelingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Focus Leveling',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}