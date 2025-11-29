/// Manage Categories Screen
///
/// Allows users to create, edit, and delete task categories.
/// Categories are used to organize tasks and track mastery progress.
///
/// **Features**:
/// - List of all categories
/// - Add new category button
/// - Edit category name, color, and icon
/// - Delete categories (with confirmation)
/// - Color picker (12 preset colors)
/// - Icon picker (common category icons)
/// - Category XP and mastery display
///
/// **Category Properties**:
/// - Name: Category label
/// - Color: Visual identifier
/// - Icon: Material icon
/// - XP: Accumulated experience points
/// - Mastery Level: Calculated from XP
///
/// **Interactions**:
/// - Tap "Add Category": Open create form
/// - Tap category: Edit category details
/// - Tap delete icon: Confirm and delete category
/// - Pick color: Show color picker
/// - Pick icon: Show icon picker
///
/// **Preset Options**:
/// - 12 colors matching app theme
/// - Common category icons (work, study, health, etc.)
///
/// **State Management**:
/// - CategoryViewModel: Category CRUD operations
///
/// **Warnings**:
/// - Deleting category doesn't delete associated tasks
/// - Tasks from deleted category become uncategorized
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:focus_leveling/data/models/category.dart';
import 'package:focus_leveling/viewmodels/category_viewmodel.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_card.dart';
import '../widgets/neo_button.dart';

class ManageCategoriesScreen extends StatelessWidget {
  const ManageCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeoTheme.background,
      appBar: AppBar(
        backgroundColor: NeoTheme.background,
        elevation: 0,
        title: const Text(
          'Manage Categories',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Consumer<CategoryViewModel>(
        builder: (context, vm, child) {
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vm.categories.length,
            itemBuilder: (context, index) {
              final category = vm.categories[index];
              return NeoCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: CircleAvatar(
                      backgroundColor: Color(category.color),
                      child: Icon(
                        IconData(category.icon, fontFamily: 'MaterialIcons'),
                        color: Colors.white,
                      ),
                    ),
                  ),
                  title: Text(
                    category.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Level: ${category.badge}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: NeoTheme.primary),
                        onPressed: () => _showCategoryDialog(context, category),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: NeoTheme.accent),
                        onPressed: () => _confirmDelete(context, category),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: NeoTheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: NeoTheme.neoRadius,
          side: const BorderSide(color: Colors.black, width: 3),
        ),
        onPressed: () => _showCategoryDialog(context, null),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  void _showCategoryDialog(BuildContext context, Category? category) {
    showDialog(
      context: context,
      builder: (context) => CategoryDialog(category: category),
    );
  }

  void _confirmDelete(BuildContext context, Category category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<CategoryViewModel>(
                context,
                listen: false,
              ).deleteCategory(category.id!);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class CategoryDialog extends StatefulWidget {
  final Category? category;

  const CategoryDialog({super.key, this.category});

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late int _selectedColor;
  late int _selectedIcon;

  final List<int> _colors = [
    0xFF2196F3, // Blue
    0xFF4CAF50, // Green
    0xFFFF9800, // Orange
    0xFFF44336, // Red
    0xFF9C27B0, // Purple
    0xFF00BCD4, // Cyan
    0xFF9E9E9E, // Grey
    0xFFFFEB3B, // Yellow
    0xFF795548, // Brown
    0xFFE91E63, // Pink
    0xFF3F51B5, // Indigo
    0xFFCDDC39, // Lime
  ];

  final List<IconData> _icons = [
    // Education & Learning
    Icons.school,
    Icons.menu_book,
    Icons.psychology,
    Icons.science,
    Icons.calculate,
    Icons.translate,

    // Work & Professional
    Icons.work,
    Icons.business_center,
    Icons.computer,
    Icons.code,
    Icons.edit,
    Icons.folder,

    // Health & Fitness
    Icons.fitness_center,
    Icons.self_improvement,
    Icons.spa,
    Icons.local_hospital,
    Icons.sports_soccer,
    Icons.directions_run,

    // Creative & Arts
    Icons.palette,
    Icons.music_note,
    Icons.camera,
    Icons.movie,
    Icons.brush,
    Icons.piano,

    // Daily Life
    Icons.restaurant,
    Icons.shopping_cart,
    Icons.home,
    Icons.directions_car,
    Icons.flight,
    Icons.hotel,

    // Hobbies & Entertainment
    Icons.videogame_asset,
    Icons.sports_esports,
    Icons.casino,
    Icons.headphones,
    Icons.pets,
    Icons.park,

    // Social & Communication
    Icons.person,
    Icons.group,
    Icons.forum,
    Icons.mail,
    Icons.phone,
    Icons.celebration,

    // Finance & Shopping
    Icons.attach_money,
    Icons.account_balance,
    Icons.credit_card,
    Icons.shopping_bag,
    Icons.local_offer,
    Icons.savings,

    // Personal Development
    Icons.emoji_events,
    Icons.lightbulb,
    Icons.star,
    Icons.favorite,
    Icons.track_changes,
    Icons.military_tech,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _selectedColor = widget.category?.color ?? _colors[0];
    _selectedIcon = widget.category?.icon ?? _icons[0].codePoint;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.category == null ? 'New Category' : 'Edit Category'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Category Name'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter a name' : null,
              ),
              const SizedBox(height: 16),
              const Text(
                'Color',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _colors.map((color) {
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = color),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 1),
                      ),
                      child: CircleAvatar(
                        backgroundColor: Color(color),
                        radius: 16,
                        child: _selectedColor == color
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Icon', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _icons.map((iconData) {
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedIcon = iconData.codePoint),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 1),
                      ),
                      child: CircleAvatar(
                        backgroundColor: _selectedIcon == iconData.codePoint
                            ? NeoTheme.primary
                            : Colors.grey[200],
                        radius: 18,
                        child: Icon(
                          iconData,
                          color: _selectedIcon == iconData.codePoint
                              ? Colors.black
                              : Colors.black54,
                          size: 20,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.black)),
        ),
        NeoButton(
          onPressed: _saveCategory,
          label: 'Save',
          color: NeoTheme.primary,
        ),
      ],
    );
  }

  void _saveCategory() {
    if (_formKey.currentState!.validate()) {
      final vm = Provider.of<CategoryViewModel>(context, listen: false);
      final category = Category(
        id: widget.category?.id,
        name: _nameController.text,
        xp: widget.category?.xp ?? 0,
        color: _selectedColor,
        icon: _selectedIcon,
      );

      if (widget.category == null) {
        vm.addCategory(category);
      } else {
        vm.updateCategory(category);
      }
      Navigator.pop(context);
    }
  }
}
