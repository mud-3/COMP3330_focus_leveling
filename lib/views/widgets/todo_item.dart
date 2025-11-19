import 'package:flutter/material.dart';
import '/data/models/todo.dart';
import '../constants/colors.dart';

class ToDoItem extends StatelessWidget {
  final Todo todo;
  final void Function(int?) onToDoChanged;
  final void Function(int?) onDeleteItem;
  final void Function(int?) onEditItem;
  final void Function(int?) onViewItem;

  const ToDoItem({
    super.key,
    required this.todo,
    required this.onToDoChanged,
    required this.onDeleteItem,
    required this.onEditItem,
    required this.onViewItem,
  });

  // Function to get icon based on subject
  IconData _getTaskTypeIcon(String? subject) {
    switch (subject?.toLowerCase()) {
      case 'study':
        return Icons.school;
      case 'work':
        return Icons.work;
      case 'personal':
        return Icons.person;
      case 'sports':
        return Icons.sports_soccer;
      case 'health':
        return Icons.health_and_safety;
      case 'relaxation':
        return Icons.sports_esports;
      case 'travel':
        return Icons.flight;
      default:
        return Icons.task_alt;
    }
  }

  Color _getTaskTypeColor(String? subject) {
    switch (subject?.toLowerCase()) {
      case 'work':
        return Colors.blue;
      case 'personal':
        return Colors.green;
      case 'sports':
        return Colors.orange;
      case 'health':
        return Colors.red;
      case 'study':
        return Colors.purple;
      case 'travel':
        return Colors.teal;
      case 'relaxation':
        return Colors.indigo;
      default:
        return tdBlue;
    }
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.visibility, color: tdBlue),
                title: const Text('View'),
                onTap: () {
                  Navigator.pop(context);
                  onViewItem(todo.id);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.orange),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(context);
                  onEditItem(todo.id);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: tdRed),
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(context);
                  onDeleteItem(todo.id);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = todo.completed;
    final baseTextColor = isCompleted ? Colors.grey : tdBlack;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: ListTile(
        onTap: () {
          onToDoChanged(todo.id);
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        tileColor: isCompleted ? Colors.grey.shade100 : Colors.white,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getTaskTypeColor(todo.subject).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _getTaskTypeIcon(todo.subject),
            color: _getTaskTypeColor(todo.subject),
            size: 24,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    todo.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: baseTextColor,
                      decoration:
                          isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                    ),
                  ),
                ),
                if (isCompleted)
                  const Icon(
                    Icons.close,
                    size: 18,
                    color: Colors.grey,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Row(
                  children: List.generate(
                    todo.difficulty,
                    (index) => Icon(
                      Icons.flash_on,
                      color: isCompleted ? Colors.grey : Colors.amber,
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    ...List.generate(
                      todo.estimatedTime,
                      (index) => Icon(
                        Icons.access_time,
                        color: isCompleted ? Colors.grey : tdBlue,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
                const SizedBox(width: 12),
                if (todo.subject != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getTaskTypeColor(todo.subject).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      todo.subject!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: _getTaskTypeColor(todo.subject),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              todo.deadline != null
                  ? 'Due: ${todo.deadline!.toLocal().toString().split(' ')[0]}'
                  : 'No deadline',
              style: TextStyle(
                fontSize: 12,
                color: isCompleted ? Colors.grey : Colors.grey[600],
                decoration: isCompleted ? TextDecoration.lineThrough : null,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: InkWell(
            onTap: () => _showMoreOptions(context),
            child: Icon(
              Icons.more_horiz,
              color: Colors.grey[600],
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

