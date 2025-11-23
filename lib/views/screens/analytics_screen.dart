import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:focus_leveling/viewmodels/analytics_viewmodel.dart';
import '../constants/colors.dart';
import 'package:focus_leveling/data/services/gamification_service.dart';
import '../../viewmodels/boss_viewmodel.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    // Load analytics once when the screen is first shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsViewModel>().loadAnalytics();
      context.read<BossViewModel>().loadBosses();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AnalyticsViewModel, BossViewModel>(
      builder: (context, vm, bossVm, child) {
        return Scaffold(
          backgroundColor: tdBGColor,
          appBar: AppBar(
            backgroundColor: tdBGColor,
            elevation: 0,
            title: const Text('Analytics'),
          ),
          body: vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : vm.error != null
              ? Center(child: Text('Error: ${vm.error}'))
              : RefreshIndicator(
                  onRefresh: vm.loadAnalytics,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildTodaySummary(vm),
                      const SizedBox(height: 16),
                      _buildWeeklyHoursChart(vm),
                      const SizedBox(height: 16),
                      _buildTrophyRoom(vm, bossVm),
                      const SizedBox(height: 16),
                      _buildCompletionRateCard(vm),
                      const SizedBox(height: 16),
                      _buildStreakHeatmap(vm),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildTodaySummary(AnalyticsViewModel vm) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Today's Focus",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${vm.todayHours.toStringAsFixed(1)} hours studied',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // ... (inside class)

  Widget _buildWeeklyHoursChart(AnalyticsViewModel vm) {
    if (vm.weeklyHoursByCategory.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No study data for the last 7 days.'),
        ),
      );
    }

    final maxHours = vm.weeklyHoursByCategory.values.fold<double>(
      0,
      (p, c) => c > p ? c : p,
    );

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weekly Hours by Category',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Column(
              children: vm.weeklyHoursByCategory.entries.map((entry) {
                final category = entry.key;
                final hours = entry.value;
                final ratio = maxHours > 0 ? hours / maxHours : 0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 100,
                        child: Text(
                          category,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: ratio.clamp(0.0, 1.0) as double,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Color(
                                  vm.categories
                                      .firstWhere(
                                        (c) => c.name == category,
                                        orElse: () => vm.categories.first,
                                      )
                                      .color,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${hours.toStringAsFixed(1)}h',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrophyRoom(AnalyticsViewModel vm, BossViewModel bossVm) {
    final gamificationService = GamificationService();
    final defeatedBosses = bossVm.defeatedBosses;

    if (vm.categories.isEmpty && defeatedBosses.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trophy Room',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: vm.categories.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final category = vm.categories[index];
                final badge = gamificationService.getCategoryBadge(category.xp);
                // Simple level calc: XP / 100? Or just use badge.
                // Let's show XP and Badge.
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Color(
                      category.color,
                    ).withValues(alpha: 0.1),
                    child: Icon(
                      _getBadgeIcon(badge),
                      color: Color(category.color),
                    ),
                  ),
                  title: Text(
                    category.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('$badge • ${category.xp} XP'),
                  trailing: SizedBox(
                    width: 60,
                    child: Text(
                      badge,
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                      textAlign: TextAlign.right,
                    ),
                  ),
                );
              },
            ),
            if (defeatedBosses.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Defeated Bosses',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: defeatedBosses.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final boss = defeatedBosses[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.withOpacity(0.1),
                      child: const Icon(Icons.whatshot, color: Colors.red),
                    ),
                    title: Text(
                      boss.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Defeated on ${boss.defeatedAt?.toString().split(' ')[0]}',
                    ),
                    trailing: const Icon(
                      Icons.emoji_events,
                      color: Colors.amber,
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

  Widget _buildCompletionRateCard(AnalyticsViewModel vm) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Task Completion (Last 7 Days)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: (vm.completionRate / 100.0).clamp(0.0, 1.0),
                        strokeWidth: 6,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(tdBlue),
                      ),
                      Center(
                        child: Text(
                          '${vm.completionRate.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'Percentage of tasks with deadlines in the last 7 days that were completed.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakHeatmap(AnalyticsViewModel vm) {
    if (vm.streakHeatmap.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No streak data available.'),
        ),
      );
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Study Streak (Last 30 Days)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: vm.streakHeatmap.map((entry) {
                final value = entry['value'] as int? ?? 0;
                final studied = value > 0;
                return Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: studied ? tdBlue : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getBadgeIcon(String badgeName) {
    if (badgeName.contains('Legendary')) return Icons.workspace_premium;
    if (badgeName.contains('Pro')) return Icons.military_tech;
    if (badgeName.contains('Epic')) return Icons.star;
    if (badgeName.contains('Veteran')) return Icons.verified;
    if (badgeName.contains('Experienced')) return Icons.explore;
    if (badgeName.contains('Junior')) return Icons.school;
    return Icons.emoji_events; // Rookie
  }
}
