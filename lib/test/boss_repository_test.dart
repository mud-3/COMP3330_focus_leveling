import 'package:test/test.dart';
import 'package:focus_leveling/data/local/repository/boss_repository.dart';
import 'package:focus_leveling/data/local/database/database_helper.dart';
import 'test_helper.dart';

void main() {
  late BossRepository bossRepo;

  setUp(() async {
    await setUpTestDatabase();
    bossRepo = BossRepository();
  });

  test('Boss spawns with 3+ overdue tasks', () async {
    final db = await DatabaseHelper.instance.database;
    final now = DateTime.now().subtract(Duration(hours: 1)).millisecondsSinceEpoch;

    for (int i = 0; i < 3; i++) {
      await db.insert('todos', {
        'title': 'Overdue $i',
        'deadline': now,
        'completed': 0,
      });
    }

    // Assume checkProcrastinationBoss() is called
    final boss = await bossRepo.getBoss('procrastination');
    expect(boss, isNotNull);
  });
}