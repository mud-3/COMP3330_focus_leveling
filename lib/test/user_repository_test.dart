import 'package:test/test.dart';
import 'package:focus_leveling/data/repository/user_repository.dart';
import 'test_helper.dart';

void main() {
  late UserRepository repo;

  setUp(() async {
    await setUpTestDatabase();
    repo = UserRepository();
  });

  test('getUser returns default user if none exists', () async {
    final user = await repo.getUser();
    expect(user.name, 'Student');
    expect(user.level, 1);
  });

  test('updateUser updates user data', () async {
    var user = await repo.getUser();
    user = user.copyWith(name: 'Updated Name');
    await repo.updateUser(user);

    final updatedUser = await repo.getUser();
    expect(updatedUser.name, 'Updated Name');
  });

  test('checkIn methods work', () async {
    bool checkedIn = await repo.hasCheckedInToday();
    expect(checkedIn, false);

    await repo.markCheckInToday();
    checkedIn = await repo.hasCheckedInToday();
    expect(checkedIn, true);
  });
}
