import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../../viewmodels/analytics_viewmodel.dart';
import '../../data/services/gamification_service.dart';
import '../widgets/boss_detail_modal.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_card.dart';

class TrophyRoomScreen extends StatelessWidget {
  const TrophyRoomScreen({super.key});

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
                      showDialog(
                        context: context,
                        builder: (context) => BossDetailModal(boss: boss),
                      );
                    },
                    child: NeoCard(
                      padding: const EdgeInsets.all(8),
                      color: NeoTheme.white,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          boss.iconPath != null
                              ? Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.black,
                                      width: 2,
                                    ),
                                    color: Colors.white,
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      boss.iconPath!,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                )
                              : CircleAvatar(
                                  radius: 24,
                                  backgroundColor: NeoTheme.accent.withValues(
                                    alpha: 0.2,
                                  ),
                                  child: const Icon(
                                    Icons.whatshot,
                                    color: NeoTheme.accent,
                                    size: 24,
                                  ),
                                ),
                          const SizedBox(height: 8),
                          Text(
                            boss.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Lvl ${(boss.totalXp / 100).floor()}',
                            style: TextStyle(
                              color: Colors.black.withValues(alpha: .7),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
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
                  } else if (badgeName.contains('Veteran')) {
                    badgeIcon = Icons.star;
                    badgeColor = Colors.deepOrange;
                  } else if (badgeName.contains('Experienced')) {
                    badgeIcon = Icons.verified;
                    badgeColor = Colors.blue;
                  } else if (badgeName.contains('Junior')) {
                    badgeIcon = Icons.school;
                    badgeColor = Colors.green;
                  } else {
                    badgeIcon = Icons.person; // Rookie
                    badgeColor = Colors.grey;
                  }

                  return NeoCard(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 50,
                              height: 50,
                              child: CircularProgressIndicator(
                                value: progress,
                                backgroundColor: Colors.grey[300],
                                color: badgeColor,
                                strokeWidth: 4,
                              ),
                            ),
                            Icon(badgeIcon, color: badgeColor, size: 24),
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
                          badgeName,
                          style: TextStyle(
                            color: Colors.black.withValues(alpha: .7),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Lvl $level',
                          style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.6),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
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
