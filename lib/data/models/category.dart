class Category {
  final int? id;
  final String name;
  final int xp;

  Category({this.id, required this.name, this.xp = 0});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'xp': xp};
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(id: map['id'], name: map['name'], xp: map['xp'] ?? 0);
  }

  Category copyWith({int? id, String? name, int? xp}) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      xp: xp ?? this.xp,
    );
  }

  String get badge {
    if (xp >= 500) return 'Legendary $name Hero';
    if (xp >= 400) return 'Pro $name';
    if (xp >= 300) return 'Epic $name Warrior';
    if (xp >= 200) return '$name Veteran';
    if (xp >= 100) return 'Experienced $name Traveller';
    if (xp >= 50) return '$name Junior';
    return '$name Rookie';
  }
}
