/// Analytics ViewModel
///
/// Manages state and data for the analytics screen.
/// Aggregates data from multiple repositories to provide comprehensive statistics.
///
/// **Key Responsibilities**:
/// - Load and cache analytics data
/// - Provide weekly hours by category
/// - Calculate task completion rates
/// - Generate streak heatmaps
/// - Track today's study hours
/// - Manage category data for trophy room
///
/// **Data Sources**:
/// - AnalyticsRepository: Aggregated statistics
/// - CategoryRepository: Category information and XP
///
/// **State Properties**:
/// - `weeklyHoursByCategory`: Map of category name to hours (last 7 days)
/// - `completionRate`: Percentage of tasks completed on time
/// - `streakHeatmap`: 30-day activity visualization data
/// - `todayHours`: Total study hours today
/// - `categories`: All categories with XP for trophy display
/// - `isLoading`: Loading state indicator
/// - `error`: Error message if data loading fails
///
/// **Usage**:
/// ```dart
/// final vm = Provider.of<AnalyticsViewModel>(context);
/// await vm.loadAnalytics(); // Loads all data
/// final weeklyHours = vm.weeklyHoursByCategory; // Access data
/// ```
///
/// **Performance**:
/// - Data is cached after loading
/// - Pull-to-refresh reloads all data
/// - Notifies listeners on state changes
import 'package:flutter/material.dart';
import 'package:focus_leveling/data/repository/analytics_repository.dart';
import 'package:focus_leveling/data/repository/category_repository.dart';
import 'package:focus_leveling/data/models/category.dart';

class AnalyticsViewModel extends ChangeNotifier {
  final AnalyticsRepository _analyticsRepository = AnalyticsRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();

  // Weekly hours per category
  Map<String, double> _weeklyHoursByCategory = {};
  Map<String, double> get weeklyHoursByCategory => _weeklyHoursByCategory;

  // Task completion rate (last 7 days)
  double _completionRate = 0.0;
  double get completionRate => _completionRate;

  // Streak heatmap (last 30 days)
  List<Map<String, dynamic>> _streakHeatmap = [];
  List<Map<String, dynamic>> get streakHeatmap => _streakHeatmap;

  // Today's hours
  double _todayHours = 0.0;
  double get todayHours => _todayHours;

  // Categories with XP for Trophy Room
  List<Category> _categories = [];
  List<Category> get categories => _categories;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> loadAnalytics() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final weekly = await _analyticsRepository.getWeeklyHoursByCategory();
      final rate = await _analyticsRepository.getCompletionRate();
      final heatmap = await _analyticsRepository.getStreakHeatmap();
      final today = await _analyticsRepository.getTodayHours();
      final cats = await _categoryRepository.getCategories();

      _weeklyHoursByCategory = weekly;
      _completionRate = rate;
      _streakHeatmap = heatmap;
      _todayHours = today;
      _categories = cats;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
