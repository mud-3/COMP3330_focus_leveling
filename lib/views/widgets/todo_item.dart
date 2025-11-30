/// To-Do Item Widget
///
/// Displays a single task/quest item with interactive features.
/// Supports swipe actions, navigation to work session, and task editing.
///
/// **Features**:
/// - Slidable for delete action
/// - Click to toggle completion status
/// - Long press to edit task details
/// - Visual indicators for:
///   - Category (icon and color)
///   - Boss association (boss icon)
///   - Difficulty (colored bar)
///   - Estimated time (clock emoji display)
///   - Deadline (date display with overdue warning)
///   - Completion status (strikethrough when done)
///
/// **Interactions**:
/// - Tap: Toggle task completion
/// - Long press: Open edit modal
/// - Tap "Start Leveling Up": Navigate to work session screen
/// - Tap boss icon: Navigate to boss detail screen
/// - Swipe left: Reveal delete action
///
/// **Visual States**:
/// - Uncompleted: Normal display, colored difficulty bar
/// - Completed: Greyed out, strikethrough text
/// - Overdue: Red "OVERDUE!" label
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../data/models/todo.dart';
import '../../utils/icons.dart';
import '../constants/neobrutalism_theme.dart';
import 'neo_card.dart';
import '../screens/boss_detail_screen.dart';
import '../screens/work_session_screen.dart';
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

  /// Builds the trailing icon for the task item.
  ///
  /// Displays either:
  /// - Boss icon (from assets) if task is associated with a boss
  /// - Category icon (from AppIcons) if task has a category
  /// - null if neither is present
  ///
  /// For category icons, todo.categoryIcon stores the stable code (0-53) which
  /// is mapped to the actual IconData via AppIcons.categoryIcon().
  Widget? _buildTrailingIcon() {
    if (todo.bossIconPath != null) {
      // Boss icon from asset path
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 1),
        ),
        child: ClipOval(
          child: Image.asset(todo.bossIconPath!, fit: BoxFit.cover),
        ),
      );
    } else if (todo.categoryIcon != null) {
      // Category icon from AppIcons mapping
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: _getCategoryColor(todo.categoryColor).withValues(alpha: 0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 1),
        ),
        child: Icon(
          AppIcons.categoryIcon(todo.categoryIcon!), // Map code → IconData
          size: 18,
          color: _getCategoryColor(todo.categoryColor),
        ),
      );
    }
    return null;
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
          if (!isCompleted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WorkSessionScreen(task: todo),
              ),
            );
          }
        },
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 5,
          ),
          leading: GestureDetector(
            onTap: () => onToDoChanged(todo),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isCompleted ? NeoTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ),
          trailing: _buildTrailingIcon(),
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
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
                        color: categoryColor.withValues(alpha: 0.2),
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
                          color: NeoTheme.accent.withValues(alpha: 0.2),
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
              Wrap(
                spacing: 4,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ...List.generate(
                    todo.difficulty,
                    (index) =>
                      const Icon(Icons.bolt, size: 14, color: Colors.black),
                  ),
                  const SizedBox(width: 4),
                  // Estimated Time (Clock Emojis)
                  ...List.generate(
                    todo.estimatedTime, // 1-3 clocks
                    (index) =>
                      const Icon(Icons.access_time_rounded, size: 14, color: Colors.black),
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
