import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../data/models/todo.dart';
import '../constants/neobrutalism_theme.dart';
import 'neo_card.dart';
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
    if (colorValue == null) return NeoTheme.primary;
    return Color(colorValue);
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = todo.completed;
    final baseTextColor = isCompleted ? Colors.grey : NeoTheme.text;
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
      child: NeoCard(
        margin: const EdgeInsets.only(bottom: 20),
        padding: EdgeInsets.zero,
        onTap: () {
          onToDoChanged(todo);
        },
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 5,
          ),
          leading: GestureDetector(
            onTap: () => onToDoChanged(todo),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: categoryColor.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted ? Colors.grey : Colors.black,
                  width: 2,
                ),
              ),
              child: Icon(
                IconData(
                  todo.categoryIcon ?? 0xe88a,
                  fontFamily: 'MaterialIcons',
                ),
                color: isCompleted ? Colors.grey : Colors.black,
                size: 20,
              ),
            ),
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
                  fontWeight: FontWeight.bold,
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
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: Text(
                        todo.categoryName!,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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
                          color: NeoTheme.accent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.whatshot,
                              size: 10,
                              color: NeoTheme.accent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              todo.bossName!,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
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
                        const Icon(Icons.bolt, size: 14, color: Colors.black),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.access_time, size: 14, color: Colors.black),
                  Text(
                    ' ${todo.estimatedTime} min',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (todo.deadline != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Deadline: ${todo.deadline!.toLocal().toString().split(' ')[0]}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: NeoTheme.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
