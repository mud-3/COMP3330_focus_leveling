/// All Quests Screen
///
/// Displays the complete list of all quests/tasks (both completed and uncompleted).
/// Provides an expanded view beyond the home screen's top 3 preview.
///
/// **Features**:
/// - Full task list with scrolling
/// - Task status indicators
/// - Swipe to delete/edit actions
/// - Task completion toggle
/// - Priority-based sorting
/// - Category and boss indicators
///
/// **Display Sections**:
/// - All uncompleted tasks (prioritized)
/// - All completed tasks (in reverse order)
///
/// **Interactions**:
/// - Same as home screen ToDoItem:
///   - Tap: Navigate to work session
///   - Checkbox: Toggle completion
///   - Swipe left: Delete
///   - Swipe right: Edit
///   - Long press: Edit details
///
/// **State Management**:
/// - TodoListViewModel: Task list and operations
/// - UserViewModel: XP updates on completion
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/todo_item.dart';

class AllQuestsScreen extends StatefulWidget {
  const AllQuestsScreen({super.key});

  @override
  State<AllQuestsScreen> createState() => _AllQuestsScreenState();
}

class _AllQuestsScreenState extends State<AllQuestsScreen> {
  // Sorting state
  String _sortType = 'None'; // None, Deadline, Difficulty, Time
  bool _isAscending = true;

  void _toggleSort(String type) {
    setState(() {
      if (_sortType == type) {
        if (_isAscending) {
          _isAscending = false; // Toggle to Descending
        } else {
          _sortType = 'None'; // Reset to Default
          _isAscending = true;
        }
      } else {
        _sortType = type;
        _isAscending = true; // Default to Ascending
      }
    });
  }

  Widget _buildSortButton(String label, String type) {
    final isActive = _sortType == type;
    return InkWell(
      onTap: () => _toggleSort(type),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? NeoTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: isActive
              ? []
              : [
                  const BoxShadow(
                    color: Colors.black,
                    offset: Offset(2, 2),
                    blurRadius: 0,
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isActive ? Colors.white : Colors.black,
              ),
            ),
            if (isActive) ...[
              const SizedBox(width: 4),
              Icon(
                _isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                size: 14,
                color: Colors.white,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeoTheme.background,
      appBar: AppBar(
        title: const Text(
          'All Quests',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: NeoTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Consumer<TodoListViewModel>(
        builder: (context, todoVM, child) {
          final todos = todoVM.todos;
          final upcoming = todos.where((t) => !t.completed).toList();

          // Apply Sorting
          if (_sortType != 'None') {
            upcoming.sort((a, b) {
              int result = 0;
              switch (_sortType) {
                case 'Deadline':
                  if (a.deadline == null && b.deadline == null) {
                    result = 0;
                  } else if (a.deadline == null)
                    result = 1; // No deadline last
                  else if (b.deadline == null)
                    result = -1;
                  else
                    result = a.deadline!.compareTo(b.deadline!);
                  break;
                case 'Difficulty':
                  result = a.difficulty.compareTo(b.difficulty);
                  break;
                case 'Time':
                  result = a.estimatedTime.compareTo(b.estimatedTime);
                  break;
              }
              return _isAscending ? result : -result;
            });
          }

          return Column(
            children: [
              // Sorting Controls
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Text(
                        'Sort by:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _buildSortButton('Deadline', 'Deadline'),
                      const SizedBox(width: 8),
                      _buildSortButton('Difficulty', 'Difficulty'),
                      const SizedBox(width: 8),
                      _buildSortButton('Time', 'Time'),
                    ],
                  ),
                ),
              ),
              // List
              Expanded(
                child: upcoming.isEmpty
                    ? const Center(
                        child: Text(
                          'No upcoming quests!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: upcoming.length,
                        itemBuilder: (context, index) {
                          final todo = upcoming[index];
                          return ToDoItem(
                            todo: todo,
                            onToDoChanged: (_) async {
                              await todoVM.toggleTodo(todo);
                            },
                            onDeleteItem: (_) async {
                              await todoVM.deleteTodo(todo.id!);
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
