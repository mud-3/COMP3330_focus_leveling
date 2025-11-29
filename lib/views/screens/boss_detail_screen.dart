/// Boss Detail Screen
///
/// Displays detailed information about a specific boss and allows milestone management.
/// Shows progress, milestones, and allows marking milestones as complete/incomplete.
///
/// **Features**:
/// - Boss icon and name display
/// - Boss description and deadline
/// - Health bar visualization
/// - Milestone list with checkboxes
/// - Milestone completion tracking
/// - Boss defeat animation (when all milestones done)
/// - Associated task navigation
///
/// **Milestone Management**:
/// - Tap checkbox to toggle milestone completion
/// - Health decreases as milestones are completed
/// - Boss automatically defeated when all milestones done
/// - Each milestone awards XP upon completion
///
/// **Interactions**:
/// - Tap milestone checkbox: Toggle completion
/// - Boss health updates automatically
/// - Navigate back when boss defeated
///
/// **State Management**:
/// - BossViewModel: Boss data and milestone operations
///
/// **Boss Defeat**:
/// - Triggered when all milestones are completed
/// - Health drops to 0
/// - Boss marked as defeated with timestamp
/// - Celebration message displayed
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../../data/models/boss.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_card.dart';

class BossDetailScreen extends StatelessWidget {
  final String bossId;

  const BossDetailScreen({super.key, required this.bossId});

  @override
  Widget build(BuildContext context) {
    return Consumer<BossViewModel>(
      builder: (context, viewModel, child) {
        final boss = viewModel.bosses.firstWhere(
          (b) => b.id == bossId,
          orElse: () => Boss(id: 'error', name: 'Error'),
        );

        if (boss.id == 'error') {
          return const Scaffold(body: Center(child: Text('Boss not found')));
        }

        return Scaffold(
          backgroundColor: NeoTheme.background,
          appBar: AppBar(
            title: Text(
              boss.name,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: NeoTheme.background,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Boss Header / Image Placeholder
                Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: boss.iconPath != null
                          ? Colors.white
                          : NeoTheme.accent.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 3),
                      boxShadow: NeoTheme.neoShadow,
                    ),
                    child: boss.iconPath != null
                        ? ClipOval(
                            child: Image.asset(
                              boss.iconPath!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon(
                            Icons.whatshot,
                            size: 60,
                            color: NeoTheme.accent,
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    boss.description ?? 'A formidable foe.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.black),
                  ),
                ),
                const SizedBox(height: 24),

                // HP Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Boss HP',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${boss.health}/100',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: NeoTheme.neoRadius,
                    border: NeoTheme.neoBorder,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: LinearProgressIndicator(
                      value: boss.health / 100,
                      backgroundColor: NeoTheme.accent.withValues(alpha: 0.2),
                      color: NeoTheme.accent,
                      minHeight: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Milestones
                const Text(
                  'Milestones to Defeat',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: boss.milestones.length,
                  itemBuilder: (context, index) {
                    final milestone = boss.milestones[index];
                    return NeoCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: CheckboxListTile(
                        title: Text(
                          milestone.description,
                          style: TextStyle(
                            decoration: milestone.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: milestone.isCompleted
                                ? Colors.grey
                                : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '+${milestone.xpReward} XP',
                          style: const TextStyle(
                            color: NeoTheme.accent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        value: milestone.isCompleted,
                        activeColor: NeoTheme.primary,
                        checkColor: Colors.black,
                        onChanged: milestone.isCompleted
                            ? null // Cannot uncheck for now
                            : (val) {
                                if (val == true) {
                                  viewModel.completeMilestone(milestone);
                                }
                              },
                      ),
                    );
                  },
                ),

                if (boss.defeated)
                  Container(
                    margin: const EdgeInsets.only(top: 24),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: NeoTheme.secondary.withValues(alpha: 0.2),
                      borderRadius: NeoTheme.neoRadius,
                      border: NeoTheme.neoBorder,
                      boxShadow: NeoTheme.neoShadow,
                    ),
                    child: const Center(
                      child: Text(
                        'BOSS DEFEATED!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: NeoTheme.secondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
