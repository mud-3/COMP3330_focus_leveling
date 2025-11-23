import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../../data/models/boss.dart';
import '../constants/colors.dart';

class BossDetailScreen extends StatelessWidget {
  final String bossId;

  const BossDetailScreen({Key? key, required this.bossId}) : super(key: key);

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
          appBar: AppBar(
            title: Text(boss.name),
            backgroundColor: tdBGColor,
            elevation: 0,
            foregroundColor: tdBlack,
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
                      color: tdRed.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: tdRed, width: 2),
                    ),
                    child: const Icon(Icons.whatshot, size: 60, color: tdRed),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    boss.description ?? 'A formidable foe.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: tdGrey),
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
                LinearProgressIndicator(
                  value: boss.health / 100,
                  backgroundColor: Colors.grey[300],
                  color: tdRed,
                  minHeight: 20,
                  borderRadius: BorderRadius.circular(10),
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
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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
                          ),
                        ),
                        subtitle: Text('+${milestone.xpReward} XP'),
                        value: milestone.isCompleted,
                        activeColor: tdBlue,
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
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green),
                    ),
                    child: const Center(
                      child: Text(
                        'BOSS DEFEATED!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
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
