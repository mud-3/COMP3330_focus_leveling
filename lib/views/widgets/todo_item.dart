import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../data/models/todo.dart';
import '../constants/colors.dart';
import '../screens/boss_detail_screen.dart';
import 'edit_task_modal.dart';

class ToDoItem extends StatelessWidget {
  final Todo todo;
  final void Function(Todo) onToDoChanged;
  final void Function(int?) onDeleteItem;

  const ToDoItem({
    super.key,
    required this.todo,
    required this.onToDoChanged,
    required this.onDeleteItem,
  });

  Color _getCategoryColor(int? colorValue) {
    if (colorValue == null) return tdBlue;
    return Color(colorValue);
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = todo.completed;
    final baseTextColor = isCompleted ? Colors.grey : tdBlack;
    final categoryColor = _getCategoryColor(todo.categoryColor);

    return Slidable(
      key: Key(todo.id.toString()),
      startActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (context) {
              onDeleteItem(todo.id);
            },
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (context) {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (context) => EditTaskModal(todo: todo),
              );
            },
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Edit',
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: ListTile(
          onTap: () {
            onToDoChanged(todo);
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 5,
          ),
          tileColor: Colors.white,
          leading: Icon(
            isCompleted ? Icons.check_box : Icons.check_box_outline_blank,
            color: tdBlue,
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                todo.title,
                style: TextStyle(
                  fontSize: 16,
                  color: baseTextColor,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: 4),
              // Category & Boss Chips
              Wrap(
                spacing: 8,
                children: [
                  if (todo.categoryName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: categoryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: categoryColor.withOpacity(0.5),
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        todo.categoryName!,
                        style: TextStyle(
                          fontSize: 10,
                          color: categoryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  if (todo.bossName != null)
                    GestureDetector(
                      onTap: () {
                        // Navigate to Boss Detail
                        // We need context here, but ToDoItem is stateless.
                        // Ideally we pass a callback or use Navigator directly if context is available.
                        // Since we are in a ListTile, onTap is taken by toggle.
                        // We can use a separate GestureDetector for the chip.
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
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.5),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.whatshot,
                              size: 10,
                              color: Colors.red,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              todo.bossName!,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.red,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              // Difficulty & Time
              Row(
                children: [
                  ...List.generate(
                    todo.difficulty,
                    (index) =>
                        const Icon(Icons.bolt, size: 14, color: Colors.amber),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.access_time, size: 14, color: Colors.grey),
                  Text(
                    ' ${todo.estimatedTime} min',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              if (todo.deadline != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Deadline: ${todo.deadline!.toLocal().toString().split(' ')[0]}',
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
