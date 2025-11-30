/// User Badge Widget
///
/// Displays the user's profile information including avatar, name, level, and XP bar.
/// This is a reusable component shown in multiple screens.
///
/// **Features**:
/// - Avatar display (custom icon or default person icon)
/// - User name and level
/// - XP progress bar with current/max values
/// - Compact mode for smaller displays
/// - Real-time updates via Consumer<UserViewModel>
///
/// **Usage**:
/// ```dart
/// UserBadge() // Full size
/// UserBadge(compact: true) // Compact size
/// ```
///
/// **Display Information**:
/// - Avatar: User's selected icon or default person icon
/// - Name: User's display name
/// - Level: "Lv. X" format
/// - XP Bar: Visual progress with text "currentXP / maxXP"
///
/// **Modes**:
/// - Normal: Larger avatar (40px), full text
/// - Compact: Smaller avatar (32px), reduced text sizes

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/user_viewmodel.dart';
import '../constants/neobrutalism_theme.dart';
import 'neo_card.dart';

class UserBadge extends StatelessWidget {
  final bool compact;
  final EdgeInsetsGeometry? padding;

  const UserBadge({super.key, this.compact = false, this.padding});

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
        final currentLevelXp = user.xp % 200; // XP within current level (0-199)
        final maxXp = userVM.maxXp; // Always 200
        final progress = maxXp == 0 ? 0.0 : currentLevelXp / maxXp;

        final content = Row(
          children: [
            // Avatar
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: user.iconPath != null
                    ? Image.asset(
                        user.iconPath!,
                        height: compact ? 32 : 40,
                        width: compact ? 32 : 40,
                        fit: BoxFit.cover,
                      )
                    : Icon(
                        Icons.person,
                        size: compact ? 20 : 24,
                        color: Colors.black,
                      ),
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
                      color: NeoTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // XP Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      backgroundColor: Colors.grey[300],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        NeoTheme.primary,
                      ),
                      minHeight: compact ? 6 : 8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$currentLevelXp / $maxXp XP',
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
                      backgroundColor: NeoTheme.accent.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.red,
                      ),
                      minHeight: compact ? 6 : 8,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'HP: ${user.health}/100',
                    style: TextStyle(
                      fontSize: compact ? 9 : 10,
                      color: NeoTheme.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

        return NeoCard(
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: compact ? 8 : 12,
                vertical: compact ? 4 : 8,
              ),
          child: content,
        );
      },
    );
  }
}
