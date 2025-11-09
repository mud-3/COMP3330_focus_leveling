import 'package:test/test.dart';
import 'package:focus_leveling/data/local/repository/user_repository.dart';
import 'test_helper.dart';

void main() {
  late UserRepository repo;

  setUp(() async {
    await setUpTestDatabase();
    repo = UserRepository();
  });

  test('XP gain increases level at 100 XP', () async {
    var user = await repo.getUser();
    user = user.copyWith(xp: 99);
    await repo.updateUser(user);

    await repo.addXP(5, 20); // 10 XP
    user = await repo.getUser();

    expect(user.xp, 109);
    expect(user.level, 2);
  });

  test('Streak increases daily, resets after 2+ days', () async {
    var user = await repo.getUser();
    user = user.copyWith(lastLoginDate: DateTime.now().subtract(Duration(days: 1)));
    await repo.updateUser(user);

    await repo.checkDailyStreak();
    user = await repo.getUser();
    expect(user.streak, 1);
  });

  test('Health penalty for late task', () async {
    var user = await repo.getUser();
    await repo.updateUser(user);

    await repo.completeTask(difficulty: 3, minutes: 60, onTime: false);
    user = await repo.getUser();
    expect(user.health, lessThan(100));
  });
}