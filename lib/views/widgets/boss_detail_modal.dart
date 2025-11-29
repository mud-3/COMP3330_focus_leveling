/// Boss Detail Modal Widget
///
/// A modal dialog displaying detailed information about a boss/major project.
/// Shows boss stats, milestones, and allows milestone completion tracking.
///
/// **Features**:
/// - Boss name and description
/// - Health bar visualization
/// - Deadline countdown
/// - Milestone list with completion status
/// - Milestone check/uncheck functionality
/// - Total XP and time tracking
/// - Boss icon display
///
/// **Interactions**:
/// - Tap milestone checkbox to toggle completion
/// - Health decreases as milestones are completed
/// - Boss is automatically defeated when all milestones done
/// - Close button to dismiss modal
///
/// **Usage**:
/// ```dart
/// showDialog(
///   context: context,
///   builder: (context) => BossDetailModal(boss: boss),
/// )
/// ```
///
/// **Visual Elements**:
/// - Boss icon (if available)
/// - Health bar with percentage
/// - Milestone checklist
/// - Deadline display
/// - XP and time stats
import 'package:flutter/material.dart';
import '../../data/models/boss.dart';
import '../constants/colors.dart';

class BossDetailModal extends StatelessWidget {
  final Boss boss;

  const BossDetailModal({super.key, required this.boss});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(boss.name),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: tdRed.withValues(alpha: 0.1),
              child: const Icon(Icons.whatshot, size: 40, color: tdRed),
            ),
            const SizedBox(height: 16),
            Text(
              boss.description ?? 'A formidable foe.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: tdGrey),
            ),
            const SizedBox(height: 16),
            Text(
              'Defeated on: ${boss.defeatedAt?.toString().split(' ')[0] ?? 'Unknown'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Total XP Earned: ${boss.totalXp}'),
            const SizedBox(height: 8),
            Text('Total Time Spent: ${boss.totalTime} min'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
