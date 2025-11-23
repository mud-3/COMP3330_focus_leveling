import 'package:flutter/material.dart';
import '/data/models/todo.dart';
import '../constants/colors.dart';
import '../screens/boss_detail_screen.dart';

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

  // Function to get icon based on category
  IconData _getCategoryIcon(int? iconCode) {
    if (iconCode == null) return Icons.label;
    return IconData(iconCode, fontFamily: 'MaterialIcons');
  }

  Color _getCategoryColor(int? colorValue) {
    if (colorValue == null) return tdBlue;
    return Color(colorValue);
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
    final categoryColor = _getCategoryColor(todo.categoryColor);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: ListTile(
        onTap: () {
          onToDoChanged(todo.id);
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        tileColor: isCompleted ? Colors.grey.shade100 : Colors.white,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: categoryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _getCategoryIcon(todo.categoryIcon),
            color: categoryColor,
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
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),
                if (isCompleted)
                  const Icon(Icons.close, size: 18, color: Colors.grey),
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
                // Category & Boss Chips
                Row(
                  children: [
                    if (todo.categoryName != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Color(
                            todo.categoryColor ?? 0xFF2196F3,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: Color(
                              todo.categoryColor ?? 0xFF2196F3,
                            ).withOpacity(0.5),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (todo.categoryIcon != null) ...[
                              Icon(
                                IconData(
                                  todo.categoryIcon!,
                                  fontFamily: 'MaterialIcons',
                                ),
                                size: 12,
                                color: Color(todo.categoryColor ?? 0xFF2196F3),
                              ),
                              const SizedBox(width: 4),
                            ],
                            Text(
                              todo.categoryName!,
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(todo.categoryColor ?? 0xFF2196F3),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (todo.bossName != null)
                      GestureDetector(
                        onTap: () {
                          if (todo.bossId != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    BossDetailScreen(bossId: todo.bossId!),
                              ),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: Colors.purple.withOpacity(0.5),
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.whatshot,
                                size: 12,
                                color: Colors.purple,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                todo.bossName!,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.purple,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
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
            child: Icon(Icons.more_horiz, color: Colors.grey[600], size: 20),
          ),
        ),
      ),
    );
  }
}
