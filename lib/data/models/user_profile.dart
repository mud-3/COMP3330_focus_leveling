/// User Profile Model
///
/// Represents the user's profile and progress in the Focus Leveling system.
///
/// **Fields**:
/// - [id]: Unique user identifier (always 1 for single-user app)
/// - [name]: User's display name
/// - [level]: Current experience level
/// - [xp]: Experience points
/// - [health]: Health points (0-100)
/// - [streak]: Consecutive days of activity
/// - [totalHours]: Total study time accumulated
/// - [lastLoginDate]: Last time user opened the app
/// - [iconPath]: Path to user's avatar icon
/// - [notificationsEnabled]: Whether notifications are enabled
class UserProfile {
  final int id;
  final String name;
  final int level;
  final int xp;
  final int health;
  final int streak;
  final double totalHours;
  final DateTime lastLoginDate;
  final String? iconPath;
  final bool notificationsEnabled;

  UserProfile({
    required this.id,
    required this.name,
    required this.level,
    required this.xp,
    required this.health,
    required this.streak,
    required this.totalHours,
    required this.lastLoginDate,
    this.iconPath,
    this.notificationsEnabled = true,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'],
      name: map['name'] ?? 'Student',
      level: map['level'] ?? 1,
      xp: map['xp'] ?? 0,
      health: map['health'] ?? 100,
      streak: map['streak'] ?? 0,
      totalHours: (map['total_hours'] ?? 0.0).toDouble(),
      lastLoginDate: DateTime.fromMillisecondsSinceEpoch(
        map['last_login_date'] ?? 0,
      ),
      iconPath: map['icon_path'],
      notificationsEnabled: (map['notifications_enabled'] ?? 1) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'level': level,
      'xp': xp,
      'health': health,
      'streak': streak,
      'total_hours': totalHours,
      'last_login_date': lastLoginDate.millisecondsSinceEpoch,
      'icon_path': iconPath,
      'notifications_enabled': notificationsEnabled ? 1 : 0,
    };
  }

  UserProfile copyWith({
    int? id,
    String? name,
    int? level,
    int? xp,
    int? health,
    int? streak,
    double? totalHours,
    DateTime? lastLoginDate,
    String? iconPath,
    bool? notificationsEnabled,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      health: health ?? this.health,
      streak: streak ?? this.streak,
      totalHours: totalHours ?? this.totalHours,
      lastLoginDate: lastLoginDate ?? this.lastLoginDate,
      iconPath: iconPath ?? this.iconPath,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
