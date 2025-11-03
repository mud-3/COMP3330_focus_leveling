import 'package:flutter/material.dart';
import 'package:focus_leveling/view/home_screen.dart';

void main() {
  runApp(const FocusLevelingApp());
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
