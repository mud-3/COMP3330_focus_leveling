import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';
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

  @visibleForTesting
  static void reset() {
    _database = null;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 10, // Bumped for Settings features
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    // === Categories Table ===
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        xp INTEGER DEFAULT 0,
        color INTEGER DEFAULT 4280391411, -- 0xFF2196F3 (Blue)
        icon INTEGER DEFAULT 59530 -- 0xe88a (Label)
      )
    ''');

    // Insert default categories
    final defaultCategories = [
      {
        'name': 'Computer Science',
        'color': 0xFF2196F3,
        'icon': Icons.code.codePoint,
      },
      {'name': 'Science', 'color': 0xFF4CAF50, 'icon': Icons.science.codePoint},
      {
        'name': 'Mathematics',
        'color': 0xFFFF9800,
        'icon': Icons.calculate.codePoint,
      },
      {
        'name': 'Economics',
        'color': 0xFF9C27B0,
        'icon': Icons.account_balance.codePoint,
      },
      {
        'name': 'Literature',
        'color': 0xFFF44336,
        'icon': Icons.menu_book.codePoint,
      },
      {
        'name': 'Sports',
        'color': 0xFF00BCD4,
        'icon': Icons.fitness_center.codePoint,
      },
      {'name': 'Music', 'color': 0xFF9E9E9E, 'icon': Icons.piano.codePoint},
      {'name': 'Arts', 'color': 0xFFFFEB3B, 'icon': Icons.brush.codePoint},
      {'name': 'Personal', 'color': 0xFF795548, 'icon': Icons.person.codePoint},
    ];
    for (var cat in defaultCategories) {
      await db.insert('categories', {
        'name': cat['name'],
        'xp': 0,
        'color': cat['color'],
        'icon': cat['icon'],
      });
    }

    // === Existing Todo Table (Updated) ===
    await db.execute('''
    CREATE TABLE todos (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      subject TEXT, -- Deprecated, use category_id
      category_id INTEGER, -- NEW
      priority INTEGER NOT NULL DEFAULT 2,
      difficulty INTEGER NOT NULL DEFAULT 3,
      estimated_time INTEGER NOT NULL,
      deadline INTEGER,
      completed INTEGER NOT NULL DEFAULT 0,
      completed_date TEXT,
      start_time TEXT,
      boss_id TEXT,
      FOREIGN KEY (category_id) REFERENCES categories (id)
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
        last_login_date INTEGER DEFAULT 0,
        icon_path TEXT,
        notifications_enabled INTEGER DEFAULT 1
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
      'last_login_date': 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    // === New: Study Sessions ===
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        todo_id INTEGER,
        subject TEXT, -- Deprecated
        session_name TEXT, -- NEW
        category_id INTEGER, -- NEW
        start_time INTEGER,
        end_time INTEGER,
        duration INTEGER DEFAULT 0,
        xp_earned INTEGER DEFAULT 0,
        FOREIGN KEY (todo_id) REFERENCES todos (id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES categories (id)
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
        defeated_at INTEGER,
        start_time INTEGER,
        deadline INTEGER,
        total_xp INTEGER DEFAULT 0,
        total_time INTEGER DEFAULT 0,
        icon_path TEXT
      )
    ''');

    // === New: Milestones ===
    await db.execute('''
      CREATE TABLE milestones (
        id TEXT PRIMARY KEY,
        boss_id TEXT NOT NULL,
        description TEXT NOT NULL,
        is_completed INTEGER DEFAULT 0,
        deadline INTEGER,
        order_index INTEGER DEFAULT 0,
        xp_reward INTEGER DEFAULT 50,
        FOREIGN KEY (boss_id) REFERENCES bosses (id) ON DELETE CASCADE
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
        'description': 'Complete a task before 9 AM',
      },
      {
        'id': 'night_owl',
        'title': 'Night Owl',
        'description': 'Study past 11 PM',
      },
      {
        'id': 'week_streak',
        'title': 'Week Warrior',
        'description': 'Maintain a 7-day streak',
      },
      {
        'id': 'marathon',
        'title': 'Marathon Studier',
        'description': 'Study for 3+ hours in one session',
      },
    ];

    for (var a in defaultAchievements) {
      batch.insert(
        'achievements',
        a,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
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
      await db.insert(
        'world_zones',
        z,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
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
      try {
        await db.execute('ALTER TABLE todos ADD COLUMN start_time TEXT');
      } catch (e) {
        // Ignore if already exists
      }
    }

    if (oldVersion < 4) {
      // === New: Categories ===
      await db.execute('''
        CREATE TABLE categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          xp INTEGER DEFAULT 0
        )
      ''');

      // Insert default categories
      final defaultCategories = [
        'Work',
        'Personal',
        'Sports',
        'Health',
        'Study',
        'Travel',
        'Relaxation',
        'Other',
      ];
      for (var name in defaultCategories) {
        await db.insert('categories', {'name': name, 'xp': 0});
      }

      // Add category_id to todos and sessions
      await db.execute('ALTER TABLE todos ADD COLUMN category_id INTEGER');
      await db.execute('ALTER TABLE sessions ADD COLUMN category_id INTEGER');

      // Migrate existing data (Subject -> Category ID)
      // 1. Get all todos
      final todos = await db.query('todos');
      for (var todo in todos) {
        final subject = todo['subject'] as String?;
        if (subject != null && subject.isNotEmpty) {
          // Find or create category
          var catRes = await db.query(
            'categories',
            where: 'name = ?',
            whereArgs: [subject],
          );
          int catId;
          if (catRes.isNotEmpty) {
            catId = catRes.first['id'] as int;
          } else {
            catId = await db.insert('categories', {'name': subject, 'xp': 0});
          }
          // Update todo
          await db.update(
            'todos',
            {'category_id': catId},
            where: 'id = ?',
            whereArgs: [todo['id']],
          );
        }
      }

      // 2. Get all sessions
      final sessions = await db.query('sessions');
      for (var session in sessions) {
        final subject = session['subject'] as String?;
        if (subject != null && subject.isNotEmpty) {
          // Find or create category
          var catRes = await db.query(
            'categories',
            where: 'name = ?',
            whereArgs: [subject],
          );
          int catId;
          if (catRes.isNotEmpty) {
            catId = catRes.first['id'] as int;
          } else {
            catId = await db.insert('categories', {'name': subject, 'xp': 0});
          }
          // Update session
          await db.update(
            'sessions',
            {'category_id': catId},
            where: 'id = ?',
            whereArgs: [session['id']],
          );
        }
      }
    }

    if (oldVersion < 5) {
      // Add color and icon columns to categories
      try {
        await db.execute(
          'ALTER TABLE categories ADD COLUMN color INTEGER DEFAULT 4280391411',
        );
        await db.execute(
          'ALTER TABLE categories ADD COLUMN icon INTEGER DEFAULT 59530',
        );
      } catch (e) {
        // Ignore if already exists
      }
    }
    if (oldVersion < 6) {
      // Add session_name column to sessions
      try {
        await db.execute('ALTER TABLE sessions ADD COLUMN session_name TEXT');
      } catch (e) {
        // Ignore if already exists
      }
    }
    if (oldVersion < 7) {
      // === Boss Feature ===
      await db.execute('''
        CREATE TABLE bosses (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          description TEXT,
          health INTEGER DEFAULT 100,
          defeated INTEGER DEFAULT 0,
          defeated_at INTEGER,
          start_time INTEGER,
          deadline INTEGER,
          total_xp INTEGER DEFAULT 0,
          total_time INTEGER DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE milestones (
          id TEXT PRIMARY KEY,
          boss_id TEXT NOT NULL,
          description TEXT NOT NULL,
          is_completed INTEGER DEFAULT 0,
          deadline INTEGER,
          order_index INTEGER DEFAULT 0,
          xp_reward INTEGER DEFAULT 50,
          FOREIGN KEY (boss_id) REFERENCES bosses (id) ON DELETE CASCADE
        )
      ''');

      try {
        await db.execute('ALTER TABLE todos ADD COLUMN boss_id TEXT');
      } catch (e) {
        // Ignore if already exists
      }
    }

    if (oldVersion < 8) {
      // Add icon_path to bosses table
      try {
        await db.execute('ALTER TABLE bosses ADD COLUMN icon_path TEXT');
      } catch (e) {
        // Ignore if already exists
      }
    }

    if (oldVersion < 9) {
      // Add icon_path to user_profile table
      try {
        await db.execute('ALTER TABLE user_profile ADD COLUMN icon_path TEXT');
      } catch (e) {
        // Ignore if already exists
      }
    }
    if (oldVersion < 10) {
      // Add notifications_enabled to user_profile
      try {
        await db.execute(
          'ALTER TABLE user_profile ADD COLUMN notifications_enabled INTEGER DEFAULT 1',
        );
      } catch (e) {
        // Ignore
      }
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
    return await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  // === New: User Profile ===
  Future<Map<String, dynamic>?> getUserProfile() async {
    final db = await instance.database;
    final result = await db.query(
      'user_profile',
      where: 'id = ?',
      whereArgs: [1],
    );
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

  // === Reset Database ===
  Future<void> resetDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'focus_leveling.db');

    // Close existing connection
    if (_database != null) {
      await _database!.close();
      _database = null;
    }

    // Delete the database file
    try {
      await deleteDatabase(path);
    } catch (e) {
      // If delete fails, try to just clear tables
      if (_database != null) {
        await _database!.execute('DELETE FROM todos');
        await _database!.execute('DELETE FROM sessions');
        await _database!.execute('DELETE FROM categories');
        await _database!.execute('DELETE FROM user_profile');
        await _database!.execute('DELETE FROM achievements');
        await _database!.execute('DELETE FROM bosses');
        await _database!.execute('DELETE FROM milestones');
        await _database!.execute('DELETE FROM world_zones');
        await _database!.execute('DELETE FROM app_meta');
      }
    }

    // Re-initialize (this will trigger _createDB and seed default data)
    _database = await _initDB('focus_leveling.db');
  }
}
