import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../../viewmodels/analytics_viewmodel.dart';
import '../../data/services/gamification_service.dart';
import '../widgets/boss_detail_modal.dart';
import '../constants/neobrutalism_theme.dart';

class TrophyRoomScreen extends StatelessWidget {
  const TrophyRoomScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bossVM = context.watch<BossViewModel>();
    final analyticsVM = context.watch<AnalyticsViewModel>();
    final defeatedBosses = bossVM.defeatedBosses;
    final categories = analyticsVM.categories;
    final gamificationService = GamificationService();

    return Scaffold(
      backgroundColor: NeoTheme.background,
      appBar: AppBar(
        title: const Text(
          'Trophy Room',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: NeoTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Defeated Bosses Section
            if (defeatedBosses.isNotEmpty) ...[
              const Text(
                'Defeated Bosses',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.8,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: defeatedBosses.length,
                itemBuilder: (context, index) {
                  final boss = defeatedBosses[index];
                  return GestureDetector(
                    onTap: () {
                      // Show boss details
                      showDialog(
                        context: context,
                        builder: (context) => BossDetailModal(boss: boss),
                      );
                    },
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 30,
                            backgroundColor: NeoTheme.accent.withOpacity(0.2),
                            child: const Icon(
                              Icons.whatshot,
                              color: NeoTheme.accent,
                              size: 30,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          boss.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Lvl ${(boss.totalXp / 100).floor()}',
                          style: TextStyle(
                            color: Colors.black.withOpacity(0.7),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
            ],

            // Category Trophies Section
            if (categories.isNotEmpty) ...[
              const Text(
                'Category Mastery',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.8,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final level = gamificationService.getLevelFromXP(category.xp);
                  final badgeName = gamificationService.getCategoryBadge(
                    category.xp,
                  );

                  // Calculate XP progress
                  // Assuming 100 XP per level for simplicity based on getLevelFromXP
                  final currentLevelXp = category.xp % 100;
                  final nextLevelXp = 100;
                  final progress = currentLevelXp / nextLevelXp;

                  IconData badgeIcon;
                  Color badgeColor;

                  // Assign icon based on rank/badge name
                  if (badgeName.contains('Legendary')) {
                    badgeIcon = Icons.military_tech;
                    badgeColor = Colors.amber;
                  } else if (badgeName.contains('Pro')) {
                    badgeIcon = Icons.workspace_premium;
                    badgeColor = Colors.purple;
                  } else if (badgeName.contains('Epic')) {
                    badgeIcon = Icons.star;
                    badgeColor = Colors.deepOrange;
                  } else if (badgeName.contains('Veteran')) {
                    badgeIcon = Icons.verified;
                    badgeColor = Colors.blue;
                  } else if (badgeName.contains('Experienced')) {
                    badgeIcon = Icons.explore;
                    badgeColor = Colors.teal;
                  } else if (badgeName.contains('Junior')) {
                    badgeIcon = Icons.school;
                    badgeColor = Colors.green;
                  } else {
                    badgeIcon = Icons.person; // Rookie
                    badgeColor = Colors.grey;
                  }

                  return Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 60, // Adjust size as needed
                            height: 60, // Adjust size as needed
                            child: CircularProgressIndicator(
                              value: progress,
                              backgroundColor: Colors.grey[300],
                              color: badgeColor,
                              strokeWidth: 6,
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 24,
                              backgroundColor: badgeColor.withOpacity(0.2),
                              child: Icon(
                                badgeIcon,
                                color: badgeColor,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '$badgeName (Lvl $level)',
                        style: TextStyle(
                          color: Colors.black.withOpacity(0.7),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${category.xp} XP',
                        style: TextStyle(
                          color: Colors.black.withOpacity(0.6),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
