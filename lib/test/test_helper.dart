import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:focus_leveling/data/local/database/database_helper.dart';

/// Sets up an in-memory test database and runs the schema
Future<void> setUpTestDatabase() async {
  // 1. Initialize FFI (replaces sqfliteFfiInit)
  DatabaseFactory? databaseFactoryFfi;

  // 2. Force a fresh in-memory DB
  final dbPath = inMemoryDatabasePath;
  final db = await databaseFactory.openDatabase(dbPath);

  // 3. Trigger DatabaseHelper to create tables
  // This calls _initDB → onCreate → _createDB
  final helper = DatabaseHelper.instance;
  await helper.database; // This builds the schema

  // Optional: Close if you want to reopen fresh per test
  await db.close();
}