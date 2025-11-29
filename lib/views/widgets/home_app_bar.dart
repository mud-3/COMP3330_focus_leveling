/// Home App Bar Widget
///
/// Custom app bar for the home screen featuring daily check-in functionality.
/// Displays a check-in button that awards XP and maintains streak tracking.
///
/// **Features**:
/// - Daily check-in button
/// - XP reward (+50 XP)
/// - Streak tracking
/// - Success/failure feedback via SnackBar
/// - Animated confetti effect on successful check-in
///
/// **Behavior**:
/// - Only allows one check-in per day
/// - Awards 50 XP on check-in
/// - Updates streak counter
/// - Shows appropriate feedback messages
///
/// **Usage**:
/// ```dart
/// Scaffold(
///   appBar: HomeAppBar(),
///   body: ...
/// )
/// ```

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/user_viewmodel.dart';
import '../constants/neobrutalism_theme.dart';
import 'neo_button.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({Key? key}) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  Future<void> _handleCheckIn(
    BuildContext context,
    UserViewModel userVM,
  ) async {
    final success = await userVM.dailyCheckIn();
    if (!context.mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already checked in today!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.star, color: Colors.amber),
            SizedBox(width: 8),
            Text('+50 XP Check-in successful!'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userVM = context.watch<UserViewModel>();
    final name = userVM.user?.name ?? 'Warrior';

    return AppBar(
      backgroundColor: NeoTheme.background,
      elevation: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Welcome, $name',
            style: const TextStyle(
              color: NeoTheme.text,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              // CHECK-IN BUTTON: Icon + Text
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: NeoButton(
                  onPressed: () => _handleCheckIn(context, userVM),
                  icon: Icons.card_giftcard,
                  label: 'Check In',
                  color: NeoTheme.secondary,
                  textColor: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
