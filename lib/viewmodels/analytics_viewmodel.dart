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
