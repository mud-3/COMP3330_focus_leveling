/// Boss List Screen
///
/// Displays all bosses (both active and defeated).
/// Allows navigation to individual boss details and creation of new bosses.
///
/// **Features**:
/// - List of all bosses with status indicators
/// - Boss health bars
/// - Defeated status display
/// - Navigation to boss details
/// - Add new boss button
/// - Visual distinction between active and defeated bosses
///
/// **Boss Display**:
/// - Boss icon (if available)
/// - Boss name and description
/// - Health bar (for active bosses)
/// - Deadline countdown
/// - Defeated timestamp (for completed bosses)
///
/// **Interactions**:
/// - Tap boss card: Navigate to boss detail screen
/// - Tap "Add Boss": Navigate to add boss screen
/// - Pull to refresh: Reload boss list
///
/// **State Management**:
/// - BossViewModel: Boss data and loading state
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_card.dart';
import '../widgets/neo_button.dart';
import 'add_boss_screen.dart';
import 'boss_detail_screen.dart';

class BossListScreen extends StatefulWidget {
  const BossListScreen({super.key});

  @override
  State<BossListScreen> createState() => _BossListScreenState();
}

class _BossListScreenState extends State<BossListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BossViewModel>().loadBosses();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeoTheme.background,
      appBar: AppBar(
        title: const Text(
          'Active Bosses',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: NeoTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Consumer<BossViewModel>(
        builder: (context, viewModel, child) {
          final activeBosses = viewModel.activeBosses;

          if (activeBosses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.emoji_events_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No active bosses.',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  NeoButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddBossScreen(),
                        ),
                      );
                    },
                    icon: Icons.add,
                    label: 'Summon Boss',
                    color: NeoTheme.primary,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: activeBosses.length,
            itemBuilder: (context, index) {
              final boss = activeBosses[index];
              return NeoCard(
                margin: const EdgeInsets.only(bottom: 16),
                padding: EdgeInsets.zero,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BossDetailScreen(bossId: boss.id),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: boss.iconPath != null
                                    ? Colors.white
                                    : NeoTheme.accent.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 2,
                                ),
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
                                      color: NeoTheme.accent,
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    boss.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (boss.deadline != null)
                                    Text(
                                      'Due: ${boss.deadline!.toString().split(' ')[0]}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              '${boss.health} HP',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: NeoTheme.accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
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
                              minHeight: 10,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${boss.milestones.where((m) => m.isCompleted).length} / ${boss.milestones.length} Milestones',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddBossScreen()),
          );
        },
        backgroundColor: NeoTheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: NeoTheme.neoRadius,
          side: const BorderSide(color: Colors.black, width: 3),
        ),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}
