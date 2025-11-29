/// Boss ViewModel
///
/// Manages boss (major project) data and operations.
/// Handles boss creation, milestone tracking, and boss defeat mechanics.
///
/// **Key Responsibilities**:
/// - Load all bosses (active and defeated)
/// - Create new bosses with milestones
/// - Complete milestones and damage boss health
/// - Defeat bosses when all milestones complete
/// - Track boss progress and status
///
/// **State Properties**:
/// - `bosses`: All bosses (active + defeated)
/// - `activeBosses`: Only undefeated bosses
/// - `defeatedBosses`: Only defeated bosses
///
/// **Boss Mechanics**:
/// - Boss starts with 100 HP
/// - Each milestone completion damages boss
/// - Boss health = 100 × (remaining milestones / total milestones)
/// - Boss defeated when all milestones completed (HP = 0)
///
/// **Milestone System**:
/// - Each milestone awards XP when completed
/// - Milestones cannot be uncompleted
/// - Boss health auto-updates on milestone completion
/// - User XP updated via UserViewModel integration
///
/// **Usage**:
/// ```dart
/// final vm = Provider.of<BossViewModel>(context);
/// await vm.addBoss(
///   name: 'Final Exams',
///   milestones: [milestone1, milestone2],
/// );
/// await vm.completeMilestone(milestone);
/// ```
///
/// **Integration**:
/// - Works with UserViewModel to award XP
/// - Bosses link to tasks in task system
/// - Defeated bosses shown in trophy room
///
/// **Data Source**:
/// - BossRepository: Database operations

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/models/boss.dart';
import '../data/repository/boss_repository.dart';
import 'user_viewmodel.dart';

class BossViewModel extends ChangeNotifier {
  final BossRepository _bossRepository = BossRepository();
  final UserViewModel? userViewModel;
  final Uuid _uuid = const Uuid();

  List<Boss> _bosses = [];
  List<Boss> get bosses => _bosses;

  List<Boss> get activeBosses => _bosses.where((b) => !b.defeated).toList();
  List<Boss> get defeatedBosses => _bosses.where((b) => b.defeated).toList();

  BossViewModel({this.userViewModel}) {
    loadBosses();
  }

  Future<void> loadBosses() async {
    _bosses = await _bossRepository.getAllBosses();
    notifyListeners();
  }

  Future<void> addBoss({
    required String name,
    String? description,
    DateTime? deadline,
    List<Milestone> milestones = const [],
    String? iconPath,
  }) async {
    final bossId = _uuid.v4();
    final newBoss = Boss(
      id: bossId,
      name: name,
      description: description,
      startTime: DateTime.now(),
      deadline: deadline,
      milestones: milestones.map((m) => m.copyWith(bossId: bossId)).toList(),
      iconPath: iconPath,
    );

    await _bossRepository.addBoss(newBoss);
    await loadBosses();
  }

  Future<void> completeMilestone(Milestone milestone) async {
    if (milestone.isCompleted) return;

    await _bossRepository.completeMilestone(milestone.id, true);

    // Award XP
    if (userViewModel != null) {
      await userViewModel!.addXP(1, 0, bonusXp: milestone.xpReward);
    }

    final boss = _bosses.firstWhere((b) => b.id == milestone.bossId);
    final damage =
        (100 / (boss.milestones.isEmpty ? 1 : boss.milestones.length)).ceil();
    final newHealth = (boss.health - damage).clamp(0, 100);

    final updatedBoss = boss.copyWith(health: newHealth);
    await _bossRepository.updateBoss(updatedBoss);

    if (newHealth == 0 && !boss.defeated) {
      await defeatBoss(updatedBoss);
    } else {
      await loadBosses();
    }
  }

  Future<void> defeatBoss(Boss boss) async {
    if (boss.defeated) return;

    await _bossRepository.defeatBoss(boss.id);

    // Award Bonus XP (e.g. 500)
    if (userViewModel != null) {
      await userViewModel!.addXP(3, 0, bonusXp: 500);
    }

    await loadBosses();
  }

  Future<void> deleteBoss(String id) async {
    await _bossRepository.deleteBoss(id);
    await loadBosses();
  }
}
