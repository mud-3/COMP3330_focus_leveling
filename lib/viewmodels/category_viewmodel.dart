/// Category ViewModel
///
/// Manages category data and operations for the app.
/// Handles CRUD operations for task categories and their mastery levels.
///
/// **Key Responsibilities**:
/// - Load all categories with XP and mastery data
/// - Add new categories
/// - Update existing categories
/// - Delete categories
/// - Track loading state
///
/// **State Properties**:
/// - `categories`: List of all categories with XP/mastery info
/// - `isLoading`: Loading state indicator
///
/// **Category Operations**:
/// - **Load**: Fetches all categories from database
/// - **Add**: Creates new category with initial 0 XP
/// - **Update**: Modifies category name, color, or icon
/// - **Delete**: Removes category (tasks remain, become uncategorized)
///
/// **Auto-loading**:
/// - Categories are loaded automatically on ViewModel initialization
/// - Manual reload available via `loadCategories()`
///
/// **Usage**:
/// ```dart
/// final vm = Provider.of<CategoryViewModel>(context);
/// await vm.addCategory(Category(name: 'Study', color: 0xFF2196F3));
/// await vm.updateCategory(category.copyWith(name: 'Work'));
/// await vm.deleteCategory(category.id!);
/// ```
///
/// **Data Source**:
/// - CategoryRepository: Database operations
///
/// **Mastery System**:
/// - Each category tracks accumulated XP
/// - XP increases when tasks in that category are completed
/// - Mastery badges calculated from total category XP
import 'package:flutter/material.dart';
import 'package:focus_leveling/data/models/category.dart';
import 'package:focus_leveling/data/repository/category_repository.dart';

class CategoryViewModel extends ChangeNotifier {
  final CategoryRepository _repository = CategoryRepository();
  List<Category> _categories = [];
  bool _isLoading = false;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;

  CategoryViewModel() {
    loadCategories();
  }

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();
    try {
      _categories = await _repository.getCategories();
    } catch (e) {
      debugPrint('Error loading categories: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCategory(Category category) async {
    await _repository.addCategory(category);
    await loadCategories();
  }

  Future<void> updateCategory(Category category) async {
    await _repository.updateCategory(category);
    await loadCategories();
  }

  Future<void> deleteCategory(int id) async {
    await _repository.deleteCategory(id);
    await loadCategories();
  }
}
