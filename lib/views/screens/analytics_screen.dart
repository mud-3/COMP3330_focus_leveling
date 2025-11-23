import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:focus_leveling/viewmodels/analytics_viewmodel.dart';
import '../constants/colors.dart';
import '../../viewmodels/boss_viewmodel.dart';
import 'trophy_room_screen.dart';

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
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Trophy Room',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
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
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.red.shade100,
                              child: const Icon(
                                Icons.whatshot,
                                color: Colors.red,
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
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: Color(
                                cat.color,
                              ).withOpacity(0.2),
                              child: Icon(
                                IconData(cat.icon, fontFamily: 'MaterialIcons'),
                                color: Color(cat.color),
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                    if (defeatedBosses.length + vm.categories.length > 5)
                      const CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.grey,
                        child: Text(
                          '...',
                          style: TextStyle(color: Colors.white),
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
}
