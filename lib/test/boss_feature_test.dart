import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';
import 'package:focus_leveling/data/database/database_helper.dart';
import 'package:focus_leveling/data/repository/boss_repository.dart';
import 'package:focus_leveling/data/repository/task_repository.dart';
import 'package:focus_leveling/data/models/boss.dart';
import 'package:focus_leveling/data/models/todo.dart';
import 'package:path/path.dart';

void main() {
  late BossRepository bossRepository;
  late TaskRepository taskRepository;

  setUpAll(() {
    // Initialize FFI
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    // Reset DatabaseHelper singleton
    DatabaseHelper.reset();

    // Get the path used by DatabaseHelper
    final databasesPath = await getDatabasesPath();
    final dbPath = join(databasesPath, 'focus_leveling.db');

    // Delete the database file to ensure a fresh start
    await databaseFactory.deleteDatabase(dbPath);
  });

  test('Boss Feature Workflow', () async {
    bossRepository = BossRepository();
    taskRepository = TaskRepository();

    // 1. Create a Boss
    final bossId = 'boss_1';
    final milestoneId = 'ms_1';
    final newBoss = Boss(
      id: bossId,
      name: 'Test Boss',
      description: 'A test boss',
      milestones: [
        Milestone(
          id: milestoneId,
          bossId: bossId,
          description: 'Test Milestone',
          xpReward: 100,
        ),
      ],
    );

    await bossRepository.addBoss(newBoss);

    // 2. Verify Boss Creation
    final fetchedBoss = await bossRepository.getBossById(bossId);
    expect(fetchedBoss, isNotNull);
    expect(fetchedBoss!.name, 'Test Boss');
    expect(fetchedBoss.milestones.length, 1);
    expect(fetchedBoss.milestones.first.description, 'Test Milestone');

    // 3. Link a Quest (Todo) to the Boss
    final todo = Todo(title: 'Boss Quest', bossId: bossId);
    final todoId = await taskRepository.addTask(todo);

    // 4. Verify Link
    final tasks = await taskRepository.getPrioritizedTasks();
    final linkedTask = tasks.firstWhere((t) => t.id == todoId);
    expect(linkedTask.bossId, bossId);
    expect(linkedTask.bossName, 'Test Boss'); // Should be joined

    // 5. Complete Milestone
    await bossRepository.completeMilestone(milestoneId, true);

    // Verify Milestone Completion
    final updatedBoss = await bossRepository.getBossById(bossId);
    expect(updatedBoss!.milestones.first.isCompleted, true);

    // 6. Defeat Boss
    await bossRepository.defeatBoss(bossId);

    // Verify Defeat
    final defeatedBoss = await bossRepository.getBossById(bossId);
    expect(defeatedBoss!.defeated, true);
    expect(defeatedBoss.health, 0);
  });
}
