import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/user_viewmodel.dart';
import '../constants/colors.dart';

class UserBadge extends StatelessWidget {
  final bool compact;
  final EdgeInsetsGeometry? padding;

  const UserBadge({Key? key, this.compact = false, this.padding})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<UserViewModel>(
      builder: (context, userVM, child) {
        final user = userVM.user;
        if (user == null) {
          return const SizedBox(
            height: 40,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        final level = user.level;
        final currentXp = user.xp;
        final maxXp = userVM.maxXp;
        final progress = maxXp == 0 ? 0.0 : currentXp / maxXp;

        final content = Row(
          children: [
            // Avatar
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/avatar.png',
                height: compact ? 32 : 40,
                width: compact ? 32 : 40,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            // Name + level + XP bar
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: compact
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    user.name,
                    style: TextStyle(
                      fontSize: compact ? 14 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Lv. $level',
                    style: TextStyle(
                      fontSize: compact ? 12 : 13,
                      color: tdBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // XP Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      backgroundColor: Colors.grey[300],
                      valueColor: const AlwaysStoppedAnimation<Color>(tdBlue),
                      minHeight: compact ? 4 : 6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$currentXp / $maxXp XP',
                    style: TextStyle(
                      fontSize: compact ? 10 : 11,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Health Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (user.health / 100).clamp(0.0, 1.0),
                      backgroundColor: Colors.red.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.red,
                      ),
                      minHeight: compact ? 3 : 5,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'HP: ${user.health}/100',
                    style: TextStyle(
                      fontSize: compact ? 9 : 10,
                      color: Colors.red[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

        return Container(
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: compact ? 8 : 12,
                vertical: compact ? 4 : 8,
              ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: content,
        );
      },
    );
  }
}
