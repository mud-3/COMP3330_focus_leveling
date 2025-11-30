/// Settings Screen
///
/// User preferences and app configuration screen.
/// Allows customization of user profile and app settings.
///
/// **Features**:
/// - User profile editing (name, avatar)
/// - Notifications toggle
/// - Category management navigation
/// - Data management (reset all data)
/// - Developer tools (add test data)
/// - App information display
///
/// **Settings Sections**:
/// 1. **Profile**: Edit name and avatar
/// 2. **Categories**: Manage task categories
/// 3. **Notifications**: Enable/disable notifications
/// 4. **Data**: Reset all data (with confirmation)
/// 5. **Developer**: Generate test data (for testing)
///
/// **Interactions**:
/// - Tap "Edit Profile": Open profile edit dialog
/// - Tap "Manage Categories": Navigate to category management screen
/// - Toggle "Notifications": Enable/disable app notifications
/// - Tap "Reset Data": Confirm and delete all user data
/// - Tap "Add Test Data": Generate sample sessions and tasks
///
/// **Data Management**:
/// - Reset Data: Deletes all tasks, sessions, categories, and user progress
/// - Add Test Data: Generates 60 days of varied sessions for testing
///
/// **State Management**:
/// - UserViewModel: User profile and data operations
///
/// **Warnings**:
/// - Reset Data is irreversible - confirmation dialog required
/// - Test data is for development/testing purposes only
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_card.dart';
import '../widgets/neo_input.dart';
import '../../viewmodels/user_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../../viewmodels/analytics_viewmodel.dart';
import 'manage_categories_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  bool _isEditingName = false;

  // Available user icons
  final List<String> _availableIcons = List.generate(
    8,
    (index) => 'assets/images/avatars/avatar_${index + 1}.png',
  );

  @override
  void initState() {
    super.initState();
    final user = context.read<UserViewModel>().user;
    if (user != null) {
      _nameController.text = user.name;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showIconPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: NeoTheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 300,
          child: Column(
            children: [
              const Text(
                'Choose Your Avatar',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: _availableIcons.length,
                  itemBuilder: (context, index) {
                    final iconPath = _availableIcons[index];
                    return GestureDetector(
                      onTap: () {
                        context.read<UserViewModel>().updateIcon(iconPath);
                        Navigator.pop(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 2),
                          color: Colors.white,
                        ),
                        child: ClipOval(
                          child: Image.asset(iconPath, fit: BoxFit.cover),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userVM = context.watch<UserViewModel>();
    final user = userVM.user;

    if (user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: NeoTheme.background,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: NeoTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Profile',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            NeoCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Icon
                    GestureDetector(
                      onTap: () => _showIconPicker(context),
                      child: Stack(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black, width: 3),
                              color: Colors.white,
                            ),
                            child: user.iconPath != null
                                ? ClipOval(
                                    child: Image.asset(
                                      user.iconPath!,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : const Icon(
                                    Icons.person,
                                    size: 40,
                                    color: Colors.black,
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: NeoTheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black),
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Name
                    if (_isEditingName)
                      Row(
                        children: [
                          Expanded(
                            child: NeoInput(
                              controller: _nameController,
                              label: 'Name',
                              hint: 'Enter your name',
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.check, color: Colors.green),
                            onPressed: () {
                              if (_nameController.text.isNotEmpty) {
                                userVM.updateName(_nameController.text);
                                setState(() => _isEditingName = false);
                              }
                            },
                          ),
                        ],
                      )
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              user.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () {
                              _nameController.text = user.name;
                              setState(() => _isEditingName = true);
                            },
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'General',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            NeoCard(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.category, color: Colors.black),
                    title: const Text(
                      'Manage Categories',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.black,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ManageCategoriesScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(color: Colors.black, thickness: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.notifications,
                      color: Colors.black,
                    ),
                    title: const Text(
                      'Notifications',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: Switch(
                      value: user.notificationsEnabled,
                      activeThumbColor: NeoTheme.primary,
                      onChanged: (val) {
                        userVM.toggleNotifications(val);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Data',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            NeoCard(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.science, color: NeoTheme.primary),
                    title: const Text(
                      'Add Test Data',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: NeoTheme.primary,
                      ),
                    ),
                    subtitle: const Text(
                      'Generates sessions & quests',
                      style: TextStyle(fontSize: 12),
                    ),
                    onTap: () async {
                      // Generate test data
                      await userVM.generateTestData();

                      // Refresh all ViewModels to reflect the new data
                      if (context.mounted) {
                        // Refresh tasks
                        final taskVM = context.read<TodoListViewModel>();
                        await taskVM.loadTodos();
                        await taskVM.loadCategories();

                        // Refresh categories
                        final categoryVM = context.read<CategoryViewModel>();
                        await categoryVM.loadCategories();

                        // Refresh bosses
                        final bossVM = context.read<BossViewModel>();
                        await bossVM.loadBosses();

                        // Refresh analytics
                        final analyticsVM = context.read<AnalyticsViewModel>();
                        await analyticsVM.loadAnalytics();

                        // Show success message
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Test data generated! All data refreshed.')),
                          );
                        }
                      }
                    },
                  ),
                  const Divider(color: Colors.black, thickness: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.delete_forever,
                      color: NeoTheme.accent,
                    ),
                    title: const Text(
                      'Reset All Data',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: NeoTheme.accent,
                      ),
                    ),
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Reset Everything?'),
                          content: const Text(
                            'This will delete ALL data including your progress, sessions, and tasks. This cannot be undone.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text(
                                'Reset',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        // Reset all data
                        await userVM.resetAllData();

                        // Refresh all ViewModels to reflect the reset
                        if (context.mounted) {
                          // Refresh tasks
                          final taskVM = context.read<TodoListViewModel>();
                          await taskVM.loadTodos();
                          await taskVM.loadCategories();

                          // Refresh categories
                          final categoryVM = context.read<CategoryViewModel>();
                          await categoryVM.loadCategories();

                          // Refresh bosses
                          final bossVM = context.read<BossViewModel>();
                          await bossVM.loadBosses();

                          // Refresh analytics
                          final analyticsVM = context.read<AnalyticsViewModel>();
                          await analyticsVM.loadAnalytics();

                          // Show success message
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('All data reset to default! All data refreshed.'),
                              ),
                            );
                          }
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'About',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            NeoCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Focus Leveling',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Version 1.0.0',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Level up your productivity with gamified focus sessions and boss battles!',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
