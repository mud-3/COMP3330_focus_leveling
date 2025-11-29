/// Category Model
///
/// Represents a task category with associated mastery progress.
///
/// **Fields**:
/// - [id]: Unique category identifier
/// - [name]: Category display name
/// - [xp]: Experience points earned in this category (determines mastery level)
/// - [color]: Category color as ARGB integer value
/// - [icon]: Icon codepoint from Material Icons
///
/// **Mastery Levels** (based on XP):
/// - 0-49: Rookie
/// - 50-99: Junior
/// - 100-199: Experienced
/// - 200-299: Veteran
/// - 300-399: Pro
/// - 400+: Legendary
class Category {
  final int? id;
  final String name;
  final int xp;
  final int color;
  final int icon;

  Category({
    this.id,
    required this.name,
    this.xp = 0,
    this.color = 0xFF2196F3, // Default Blue
    this.icon = 0xe88a, // Default Label icon
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'xp': xp, 'color': color, 'icon': icon};
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      xp: map['xp'] ?? 0,
      color: map['color'] ?? 0xFF2196F3,
      icon: map['icon'] ?? 0xe88a,
    );
  }

  Category copyWith({int? id, String? name, int? xp, int? color, int? icon}) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      xp: xp ?? this.xp,
      color: color ?? this.color,
      icon: icon ?? this.icon,
    );
  }

  String get badge {
    if (xp >= 400) return 'Legendary $name';
    if (xp >= 300) return 'Pro $name';
    if (xp >= 200) return '$name Veteran';
    if (xp >= 100) return 'Experienced $name';
    if (xp >= 50) return '$name Junior';
    return '$name Rookie';
  }
}
