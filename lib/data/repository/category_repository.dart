/// Category Repository
///
/// Manages task categories and their mastery progress.
///
/// **Key Features**:
/// - Category CRUD operations
/// - XP/mastery tracking per category
/// - Category color and icon customization
///
/// **Mastery System**:
/// Categories gain XP as tasks are completed and sessions are logged.
/// XP determines the mastery badge level (Rookie → Legendary).

import '../database/database_helper.dart';
import '../models/category.dart';

class CategoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Adds a new category to the database.
  ///
  /// Returns the id of the newly inserted category.
  Future<int> addCategory(Category category) async {
    final db = await _dbHelper.database;
    return await db.insert('categories', category.toMap());
  }

  /// Retrieves all categories from the database.
  ///
  /// Returns a list of categories ordered by name.
  Future<List<Category>> getCategories() async {
    final db = await _dbHelper.database;
    final result = await db.query('categories', orderBy: 'name ASC');
    return result.map((e) => Category.fromMap(e)).toList();
  }

  /// Retrieves a category by its id.
  ///
  /// Returns the category if found, otherwise null.
  Future<Category?> getCategoryById(int id) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return Category.fromMap(result.first);
    }
    return null;
  }

  /// Updates an existing category in the database.
  Future<void> updateCategory(Category category) async {
    final db = await _dbHelper.database;
    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  /// Deletes a category from the database.
  Future<void> deleteCategory(int id) async {
    final db = await _dbHelper.database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  /// Adds XP to a category, identified by its id.
  ///
  /// Updates the category's XP value and, consequently, its mastery badge level.
  Future<void> addXpToCategory(int categoryId, int xpAmount) async {
    final category = await getCategoryById(categoryId);
    if (category != null) {
      final newXp = category.xp + xpAmount;
      await updateCategory(category.copyWith(xp: newXp));
    }
  }
}
