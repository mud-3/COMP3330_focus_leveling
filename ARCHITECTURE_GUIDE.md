# Focus Leveling - Architecture Quick Reference

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point, Provider setup
├── data/                     # Data layer
│   ├── database/            
│   │   └── database_helper.dart    # SQLite database manager
│   ├── models/              # Data models
│   │   ├── todo.dart               # Task/Quest model
│   │   ├── user_profile.dart       # User data model
│   │   ├── category.dart           # Category with mastery
│   │   ├── study_session.dart      # Work session model
│   │   ├── boss.dart               # Boss & Milestone models
│   │   └── achievement.dart        # Achievement model
│   ├── repository/          # Data access layer
│   │   ├── user_repository.dart    # User CRUD + check-ins
│   │   ├── task_repository.dart    # Task CRUD + prioritization
│   │   ├── session_repository.dart # Session tracking
│   │   ├── category_repository.dart# Category management
│   │   └── boss_repository.dart    # Boss management
│   └── services/
│       └── gamification_service.dart # XP/level calculations
├── viewmodels/              # Business logic layer
│   ├── user_viewmodel.dart         # User state + health system
│   ├── task_viewmodel.dart         # Task management
│   ├── session_viewmodel.dart      # Session timer
│   ├── analytics_viewmodel.dart    # Stats aggregation
│   ├── home_viewmodel.dart         # Home screen logic
│   ├── category_viewmodel.dart     # Category operations
│   └── boss_viewmodel.dart         # Boss operations
├── views/                   # UI layer
│   ├── screens/             # Full screen views
│   │   ├── home.dart               # Main dashboard
│   │   ├── calendar_screen.dart    # Session calendar
│   │   ├── analytics_screen.dart   # Progress charts
│   │   ├── work_session_screen.dart# Timer screen
│   │   ├── trophy_room_screen.dart # Category mastery
│   │   └── settings_screen.dart    # User settings
│   ├── widgets/             # Reusable components
│   │   ├── neo_button.dart         # Styled button
│   │   ├── neo_card.dart           # Styled card
│   │   ├── user_badge.dart         # User info widget
│   │   └── ...
│   └── constants/           # Theme and colors
│       ├── neobrutalism_theme.dart
│       └── colors.dart
└── utils/                   # Utilities
    ├── test_data_generator.dart    # Generate sample data
    ├── date_utils_helper.dart      # Date formatting
    └── validators.dart             # Input validation
```

## 🎯 Key Concepts

### 1. XP System
- **Base XP Formula**: `estimatedTime × difficulty × 5`
- **Session XP**: `duration_minutes × difficulty ÷ 10`
- **Level Up**: Each level requires more XP (500 + (level-1) × 200)

### 2. Health System
- **Range**: 0-100
- **Regeneration**: Slow recovery when idle
- **Depletion**: Decreases during work based on difficulty
- **Update Frequency**: Every 1 minute

### 3. Priority Score (Tasks)
- **Deadline urgency**: 0-100 points
  - Overdue: 100 points
  - <24h: 80 points
  - <72h: 50 points
  - >72h: 20 points
- **Difficulty**: 10-30 points (difficulty × 10)
- **Time pressure**: +30 if task too long for remaining time

### 4. Category Mastery
- **Rookie**: 0-49 XP
- **Junior**: 50-99 XP
- **Experienced**: 100-199 XP
- **Veteran**: 200-299 XP
- **Pro**: 300-399 XP
- **Legendary**: 400+ XP

## 🔄 Data Flow

### Creating a Task
```
UI (home.dart)
  ↓
TodoListViewModel.addTodo()
  ↓
TaskRepository.addTask()
  ↓
DatabaseHelper.addTodo()
  ↓
SQLite Database
```

### Completing a Session
```
UI (work_session_screen.dart)
  ↓
SessionViewModel.stopSession()
  ↓
SessionRepository.endSession()
  ↓
UserViewModel.completeTaskFromSession()
  ├→ Update user XP/health/hours
  ├→ Update category XP
  ├→ Check achievements
  └→ Check break reminders
  ↓
DatabaseHelper updates
  ↓
UI notified via ChangeNotifier
```

### Task Prioritization
```
TaskRepository.getPrioritizedTasks()
  ├→ SQL JOIN (todos + categories + bosses)
  ├→ Calculate priority score for each task
  ├→ Sort by score (highest first)
  └→ Return sorted list
```

## 🗄️ Database Schema

### Key Tables
- **`user_profile`**: Single row with user data
- **`todos`**: All tasks/quests
- **`categories`**: Task categories with XP
- **`sessions`**: Work session history
- **`bosses`**: Major projects
- **`milestones`**: Boss sub-goals
- **`achievements`**: Unlockable achievements

### Important Relationships
- `todos.category_id` → `categories.id`
- `todos.boss_id` → `bosses.id`
- `sessions.todo_id` → `todos.id`
- `sessions.category_id` → `categories.id`
- `milestones.boss_id` → `bosses.id`

## 🎨 UI Patterns

### Neobrutalism Design
- Bold colors with black borders
- Offset shadows (bottom-right)
- Sharp corners (no rounded borders)
- High contrast

### State Management
- **Provider**: For global state (ViewModels)
- **ChangeNotifier**: ViewModels notify listeners
- **Consumer/Provider.of**: Access ViewModels in UI

## 🚀 Common Operations

### Add XP to User
```dart
userViewModel.addXP(difficulty, estimatedTime, bonusXp: 0);
```

### Start a Work Session
```dart
sessionViewModel.startSession(
  todoId: task.id!,
  categoryId: task.categoryId!,
);
```

### Complete a Task
```dart
await todoListViewModel.toggleTodo(task);
// Automatically awards XP
```

### Generate Test Data
```dart
await userViewModel.generateTestData();
```

### Check Today's Sessions
```dart
final sessions = await sessionViewModel.getTodaySessions();
```

## 🔍 Debugging Tips

### Check XP Calculations
1. Enable logging in `gamification_service.dart`
2. Verify `difficulty × duration ÷ 10` for sessions
3. Check `estimatedTime × difficulty × 5` for completed tasks

### Verify Database State
```dart
final db = await DatabaseHelper.instance.database;
final result = await db.query('sessions');
print(result);
```

### Test Data Issues
- Clear all: Settings → Reset Data
- Regenerate: Settings → Add Test Data
- Check for overlapping sessions in calendar

## 📱 Screen Navigation

```
Home (Bottom Nav)
├── Home Tab
│   ├── UserBadge (top)
│   ├── Quick Stats
│   ├── Upcoming Quests
│   └── Start Leveling Up Button → Work Session Screen
├── Calendar Tab
│   ├── Month View (heatmap)
│   └── Day View (time blocks)
├── Analytics Tab
│   ├── XP Chart
│   ├── Category Distribution
│   └── Boss Progress
├── Trophy Room Tab
│   ├── Category Mastery
│   └── Defeated Bosses
└── Settings Tab
    ├── User Profile Edit
    ├── Categories Management
    ├── Notifications Toggle
    └── Developer Options
```

## 🎮 Gamification Elements

### Boss Battles
- Represent major projects
- Have multiple milestones
- Health decreases as milestones complete
- Defeat = all milestones done

### Streaks
- Daily check-in required
- Resets after 1 day gap
- Displayed on home screen

## 🔐 Data Persistence

### Local Storage (SQLite)
- All data stored locally
- No cloud sync (currently)
- Database file: `focus_leveling.db`
- Version: 10

### User Settings
- Stored in `user_profile` table
- Persisted across app restarts
- Can be reset via Settings

## 🧪 Testing Data

### Test Data Generator Creates:
- 60 days of varied work sessions
- Realistic work patterns (10% none, 20% light, 50% normal, 20% heavy)
- 9 upcoming tasks (all difficulty/time combos)
- 1 boss (COMP3330) with 6 milestones
- No overlapping sessions
- Proper XP calculations

---

**Last Updated**: November 29, 2025
**Version**: 1.0 (Post-Refactoring)

