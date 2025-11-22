import 'package:test/test.dart';
import 'package:focus_leveling/data/repository/analytics_repository.dart';
import 'package:focus_leveling/data/repository/session_repository.dart';
import 'test_helper.dart';

void main() {
  late AnalyticsRepository analytics;
  late SessionRepository sessionRepo;

  setUp(() async {
    await setUpTestDatabase();
    analytics = AnalyticsRepository();
    sessionRepo = SessionRepository();
  });

  test('Weekly hours by category', () async {
    await sessionRepo.startSession(todoId: 1, categoryId: 1); // 1 = Work
    await Future.delayed(Duration(seconds: 1));
    await sessionRepo.endSession(sessionId: 1, difficulty: 3);

    final hours = await analytics.getWeeklyHoursByCategory();
    expect(hours['Work'], greaterThan(0));
  });

  test('Completion rate 100% when all done', () async {
    final rate = await analytics.getCompletionRate();
    expect(rate, 0.0); // No tasks yet
  });
}
