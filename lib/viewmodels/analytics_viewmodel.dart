import 'package:flutter/material.dart';
import 'package:focus_leveling/data/repository/analytics_repository.dart';

class AnalyticsViewModel extends ChangeNotifier {
  final AnalyticsRepository _analyticsRepository = AnalyticsRepository();

  // Weekly hours per subject
  Map<String, double> _weeklyHoursBySubject = {};
  Map<String, double> get weeklyHoursBySubject => _weeklyHoursBySubject;

  // Task completion rate (last 7 days)
  double _completionRate = 0.0;
  double get completionRate => _completionRate;

  // Streak heatmap (last 30 days)
  List<Map<String, dynamic>> _streakHeatmap = [];
  List<Map<String, dynamic>> get streakHeatmap => _streakHeatmap;

  // Today's hours
  double _todayHours = 0.0;
  double get todayHours => _todayHours;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> loadAnalytics() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final weekly = await _analyticsRepository.getWeeklyHoursBySubject();
      final rate = await _analyticsRepository.getCompletionRate();
      final heatmap = await _analyticsRepository.getStreakHeatmap();
      final today = await _analyticsRepository.getTodayHours();

      _weeklyHoursBySubject = weekly;
      _completionRate = rate;
      _streakHeatmap = heatmap;
      _todayHours = today;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

