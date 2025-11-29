/// Home ViewModel
///
/// Manages navigation state for the home screen's bottom navigation bar.
/// Simple state holder for the currently selected tab index.
///
/// **Key Responsibilities**:
/// - Track selected navigation tab index
/// - Notify listeners on tab changes
///
/// **Navigation Tabs** (indices):
/// - 0: Home (main dashboard)
/// - 1: Calendar (session history)
/// - 2: Analytics (statistics)
/// - 3: Settings (preferences)
///
/// **State Properties**:
/// - `selectedIndex`: Currently active tab (0-3)
///
/// **Usage**:
/// ```dart
/// final vm = Provider.of<HomeViewModel>(context);
/// vm.setIndex(1); // Navigate to Calendar tab
/// final currentTab = vm.selectedIndex; // Get current tab
/// ```
///
/// **Note**: This is a lightweight ViewModel focused solely on
/// navigation state. Other screen-specific logic is handled by
/// their respective ViewModels.
import 'package:flutter/material.dart';

class HomeViewModel extends ChangeNotifier {
  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  void setIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }
}
