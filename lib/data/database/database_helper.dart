import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/todo.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('focus_leveling.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2, // Using sessions table for tracking times
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    // === Existing Todo Table (Keep!) ===
    await db.execute('''
    CREATE TABLE todos (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      subject TEXT,
      priority INTEGER NOT NULL DEFAULT 2,
      difficulty INTEGER NOT NULL DEFAULT 3,
      estimated_time INTEGER NOT NULL,
      deadline INTEGER,
      completed INTEGER NOT NULL DEFAULT 0,
      completed_date TEXT,
      start_time TEXT
    )
    ''');

    // === New: User Profile ===
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY,
        name TEXT DEFAULT 'Student',
        level INTEGER DEFAULT 1,
        xp INTEGER DEFAULT 0,
        health INTEGER DEFAULT 100,
        streak INTEGER DEFAULT 0,
        total_hours REAL DEFAULT 0.0,
        last_login_date INTEGER DEFAULT 0
      )
    ''');

    // Insert default user
    await db.insert('user_profile', {
      'id': 1,
      'name': 'Student',
      'level': 1,
      'xp': 0,
      'health': 100,
      'streak': 0,
      'total_hours': 0.0,
      'last_login_date': 0
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    // === New: Study Sessions ===
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        todo_id INTEGER,
        subject TEXT,
        start_time INTEGER,
        end_time INTEGER,
        duration INTEGER DEFAULT 0,
        xp_earned INTEGER DEFAULT 0,
        FOREIGN KEY (todo_id) REFERENCES todos (id) ON DELETE CASCADE
      )
    ''');

    // === New: Achievements ===
    await db.execute('''
      CREATE TABLE achievements (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        unlocked_at INTEGER
      )
    ''');

    // === New: Bosses ===
    await db.execute('''
      CREATE TABLE bosses (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        health INTEGER DEFAULT 100,
        defeated INTEGER DEFAULT 0,
        defeated_at INTEGER
      )
    ''');

    // === New: World Zones ===
    await db.execute('''
     CREATE TABLE world_zones (
       id TEXT PRIMARY KEY,
       name TEXT NOT NULL,
       description TEXT,
       min_level INTEGER,
       unlocked INTEGER DEFAULT 0,
       unlocked_at INTEGER
     )
     ''');

    // Pre-populate achievements
    final batch = db.batch();
    final List<Map<String, dynamic>> defaultAchievements = [
      {
        'id': 'early_bird',
        'title': 'Early Bird',
        'description': 'Complete a task before 9 AM'
      },
      {
        'id': 'night_owl',
        'title': 'Night Owl',
        'description': 'Study past 11 PM'
      },
      {
        'id': 'week_streak',
        'title': 'Week Warrior',
        'description': 'Maintain a 7-day streak'
      },
      {
        'id': 'marathon',
        'title': 'Marathon Studier',
        'description': 'Study for 3+ hours in one session'
      },
    ];

    for (var a in defaultAchievements) {
      batch.insert('achievements', a, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    // Insert default boss
    await db.insert('bosses', {
      'id': 'procrastination',
      'name': 'Procrastination Demon',
      'description': 'Appears when you have 3+ overdue tasks',
      'health': 100,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    // Insert world zones
    final zones = [
      {'id': 'campus', 'name': 'Campus Grounds', 'min_level': 1},
      {'id': 'library', 'name': 'Silent Library', 'min_level': 5},
      {'id': 'lab', 'name': 'Research Lab', 'min_level': 10},
      {'id': 'rooftop', 'name': 'Rooftop Garden', 'min_level': 15},
    ];
    for (var z in zones) {
      await db.insert('world_zones', z, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    await batch.commit();
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add new tables
      await db.execute('''
        CREATE TABLE user_profile (
          id INTEGER PRIMARY KEY,
          name TEXT DEFAULT 'Student',
          level INTEGER DEFAULT 1,
          xp INTEGER DEFAULT 0,
          health INTEGER DEFAULT 100,
          streak INTEGER DEFAULT 0,
          total_hours REAL DEFAULT 0.0,
          last_login_date INTEGER DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE sessions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          todo_id INTEGER,
          subject TEXT,
          start_time INTEGER,
          end_time INTEGER,
          duration INTEGER DEFAULT 0,
          xp_earned INTEGER DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE achievements (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          unlocked_at INTEGER
        )
      ''');

      // Insert default data
      await db.insert('user_profile', {'id': 1});
      final batch = db.batch();
      // ... insert achievements
      await batch.commit();
    }

    if (oldVersion < 3) {
      // Add start_time column to todos table
      await db.execute('ALTER TABLE todos ADD COLUMN start_time TEXT');
    }

    if (oldVersion < 3) {
      // Add start_time column to todos table
      await db.execute('ALTER TABLE todos ADD COLUMN start_time TEXT');
    }
  }

  // === Existing Todo Methods (Keep!) ===
  Future<List<Todo>> getTodos() async {
    final db = await instance.database;
    final result = await db.query('todos');
    return result.map((json) => Todo.fromMap(json)).toList();
  }

  Future<int> addTodo(Todo todo) async {
    final db = await instance.database;
    return await db.insert('todos', todo.toMap());
  }

  Future<int> updateTodo(Todo todo) async {
    final db = await instance.database;
    return await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  Future<int> deleteTodo(int id) async {
    final db = await instance.database;
    return await db.delete(
      'todos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // === New: User Profile ===
  Future<Map<String, dynamic>?> getUserProfile() async {
    final db = await instance.database;
    final result = await db.query('user_profile', where: 'id = ?', whereArgs: [1]);
    return result.isNotEmpty ? result.first : null;
  }

  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    final db = await instance.database;
    await db.update('user_profile', data, where: 'id = ?', whereArgs: [1]);
  }

  // === New: Sessions ===
  Future<int> addSession(Map<String, dynamic> session) async {
    final db = await instance.database;
    return await db.insert('sessions', session);
  }

  Future<List<Map<String, dynamic>>> getSessions() async {
    final db = await instance.database;
    return await db.query('sessions');
  }

  // === New: Achievements ===
  Future<List<Map<String, dynamic>>> getAchievements() async {
    final db = await instance.database;
    return await db.query('achievements');
  }

  Future<void> unlockAchievement(String id) async {
    final db = await instance.database;
    await db.update(
      'achievements',
      {'unlocked_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}