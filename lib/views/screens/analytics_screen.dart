/// Analytics Screen
///
/// Displays comprehensive statistics and visualizations of user progress.
/// Shows XP trends, category distribution, and productivity metrics.
///
/// **Features**:
/// - Total stats cards (Total XP, Total Hours, Current Streak)
/// - XP over time line chart (past 7 days)
/// - Category distribution pie chart
/// - Category mastery progress bars
/// - Boss progress indicators
/// - Achievement unlocked list
///
/// **Data Sources**:
/// - AnalyticsViewModel: Aggregates data from multiple repositories
/// - UserViewModel: User stats (XP, streak, hours)
/// - CategoryViewModel: Category mastery levels
/// - BossViewModel: Boss completion status
///
/// **Charts**:
/// - **XP Chart**: Line chart showing daily XP for past week
/// - **Category Pie**: Distribution of work across categories
/// - **Mastery Bars**: Progress bars for each category's mastery level
///
/// **Interactions**:
/// - Pull to refresh: Reload all analytics data
/// - Scroll: View all sections
/// - Tap category: View category details (future feature)
///
/// **Metrics Displayed**:
/// - Total XP earned all-time
/// - Total study hours
/// - Current streak (consecutive days)
/// - Daily XP trend
/// - Time distribution by category
/// - Mastery progress per category
/// - Active and defeated bosses
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:focus_leveling/viewmodels/analytics_viewmodel.dart';
import '../../utils/icons.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_card.dart';
import '../../viewmodels/boss_viewmodel.dart';
import 'trophy_room_screen.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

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
          backgroundColor: NeoTheme.background,
          appBar: AppBar(
            backgroundColor: NeoTheme.background,
            elevation: 0,
            title: const Text(
              'Analytics',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            iconTheme: const IconThemeData(color: Colors.black),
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
    return NeoCard(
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

  Widget _buildWeeklyHoursChart(AnalyticsViewModel vm) {
    if (vm.weeklyHoursByCategory.isEmpty) {
      return const NeoCard(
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

    return NeoCard(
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
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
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
                            border: Border.all(color: Colors.black, width: 1),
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
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${hours.toStringAsFixed(1)}h',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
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
    final defeatedBosses = bossVm.defeatedBosses;

    if (vm.categories.isEmpty && defeatedBosses.isEmpty) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TrophyRoomScreen()),
        );
      },
      child: NeoCard(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(
                    child: Text(
                      'Trophy Room',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    // Show up to 3 boss icons
                    ...defeatedBosses
                        .take(3)
                        .map(
                          (boss) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 2,
                                ),
                                color: boss.iconPath != null
                                    ? Colors.white
                                    : NeoTheme.accent.withValues(alpha: 0.2),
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
                                      size: 20,
                                    ),
                            ),
                          ),
                        ),
                    // Show up to 2 category icons (if space allows)
                    ...vm.categories
                        .take(5 - defeatedBosses.take(3).length)
                        .map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 2,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: Color(cat.color),
                                child: Icon(
                                  AppIcons.categoryIcon(cat.icon),
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ),
                    if (defeatedBosses.length + vm.categories.length > 5)
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                        child: const CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.grey,
                          child: Text(
                            '...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionRateCard(AnalyticsViewModel vm) {
    return NeoCard(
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
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          NeoTheme.primary,
                        ),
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

    return NeoCard(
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
                    color: studied ? NeoTheme.primary : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: Colors.black, width: 1),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
