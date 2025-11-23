import 'package:flutter/material.dart';
import '../../data/models/boss.dart';
import '../constants/colors.dart';

class BossDetailModal extends StatelessWidget {
  final Boss boss;

  const BossDetailModal({Key? key, required this.boss}) : super(key: key);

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
              backgroundColor: tdRed.withOpacity(0.1),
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
