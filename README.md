# Focus Leveling: Study & Conquer ⚔️📚

**Focus Leveling** is a gamified productivity app that helps students turn their tasks and study sessions into RPG‑style "quests". You plan your work as quests, track focused work sessions, earn XP, and review your progress in a calendar and analytics views.

![Focus Leveling Showcase](assets/screenshots/screenshot.jpeg)

## 👥 Team
This is a COMP3330 project from an HKU Computer Science team.
- **Luis** – Integration engineer & MVVM architecture on viewmodels
- **Bosco** – Database developer (data, models & SQLite)
- **John** – UI/UX designer on views (screens & widgets)

## 🚀 Features

### 🎮 Gamified Study & Quests

- **Level & XP** – Complete tasks and focus sessions to gain XP and level up your profile.
- **Quest‑style Tasks** – Each task can have a title, category, deadline, difficulty, and estimated time.
- **Boss Goals** – Long‑term goals (like big exams or projects) are modeled as "bosses" that you progress towards over time.
- **Category Mastery** – Tasks are grouped into categories (e.g. courses or areas of life), and each category builds its own XP/mastery.

### 📝 Quest / Task Management

- **Create & Manage Quests** – Add, edit, and mark quests as completed instead of using a plain to‑do list.
- **Prioritized Task List** – Upcoming quests are ordered using a simple prioritization that takes deadlines and other task properties into account.
- **Categories & Icons** – Quests can be tagged with categories that have their own colors and icons, shown across the app (home, trophy room, etc.).

### ⏱️ Focus Sessions

- **Work Session Timer** – Start a focus session for a selected quest and track the actual time spent.
- **XP from Sessions** – Ending a work session updates XP and related statistics using repositories and viewmodels (no direct DB calls from UI).
- **Manual Session Logging** – You can also log sessions for past work so your calendar and XP stay accurate.

### 📅 Calendar & History

- **Scrollable Day View** – See your work sessions as time blocks on a day view without splitting long tasks into multiple blocks.
- **Heatmap / History Overview** – A calendar‑style overview shows which days were busy, light, or had no work.
- **Session Details** – Time blocks are colored and aligned with their start/end times and related quests.

### 📊 Analytics

- **Analytics Screen** – A dedicated analytics screen summarizes your work with charts/graphs.
- **Cross‑Feature Data** – Analytics integrates data from tasks, sessions, bosses, and the user profile via repositories.
- **Streaks & Totals** – Track streaks, total hours, and category/boss progress over time.

## 🏗️ Architecture & Tech Stack

This project is built with **Flutter** and follows a clean **MVVM (Model‑View‑ViewModel)** architecture plus repositories for data access.

- **Frontend**: Flutter (Dart)
- **State Management**: Provider
- **Local Database**: SQLite (`sqflite`)
- **Architecture**: MVVM + Repository pattern, with business logic coordinated in viewmodels and services

### How to Use

Just download the APK from the [releases page](https://github.com/mud-3/COMP3330_focus_leveling/releases/latest) onto your Android device!

### Project Structure

```text
lib/
├── main.dart                     # App entry point, navigation, and global providers
├── data/                         # Data layer
│   ├── database/
│   │   └── database_helper.dart        # SQLite database helper & migrations
│   ├── models/                        # Core data models (tasks/quests, sessions, bosses, user profile, categories)
│   │   ├── todo.dart                       # Task/quest model
│   │   ├── user_profile.dart               # User profile & progression
│   │   ├── category.dart                   # Category with color, icon & mastery
│   │   ├── study_session.dart              # Logged work/focus session
│   │   └── boss.dart                       # Boss & milestone models
│   ├── repository/                    # Repositories wrapping raw database access
│   │   ├── user_repository.dart            # User CRUD, profile & streak updates
│   │   ├── task_repository.dart            # Task CRUD & prioritization logic
│   │   ├── session_repository.dart         # Session tracking & queries
│   │   ├── category_repository.dart        # Category CRUD & mastery tracking
│   │   ├── boss_repository.dart            # Boss CRUD & progress
│   │   ├── analytics_repository.dart       # Aggregated stats for analytics
│   │   ├── world_repository.dart           # World / progression data
│   │   └── break_repository.dart           # Break / rest data
│   └── services/
│       └── gamification_service.dart       # XP, level, health & rewards logic
├── utils/                           # Shared utilities
│   ├── date_utils_helper.dart            # Date/time helpers & formatting
│   ├── validators.dart                   # Input validation
│   └── test_data_generator.dart          # Generate realistic sample data
├── viewmodels/                      # MVVM viewmodels (business logic)
│   ├── user_viewmodel.dart               # User state, XP, health & streaks
│   ├── task_viewmodel.dart               # Task list, completion & test data
│   ├── session_viewmodel.dart            # Session timer & session lifecycle
│   ├── analytics_viewmodel.dart          # Stats aggregation for analytics UI
│   ├── home_viewmodel.dart               # Home screen orchestration
│   ├── category_viewmodel.dart           # Category CRUD & mastery state
│   └── boss_viewmodel.dart               # Boss list, progress & details
└── views/                           # UI layer
    ├── constants/                   # Theming and styling
    │   ├── neobrutalism_theme.dart       # Neobrutalist theme & widgets styles
    │   └── colors.dart                    # Central color palette
    ├── screens/                     # Major UI screens
    │   ├── home.dart                     # Main dashboard & bottom navigation
    │   ├── calendar_screen.dart          # Session calendar (day view + heatmap)
    │   ├── analytics_screen.dart         # Analytics charts & metrics
    │   ├── work_session_screen.dart      # Focus timer & session controls
    │   ├── trophy_room_screen.dart       # Category mastery & defeated bosses
    │   ├── settings_screen.dart          # Settings & developer tools
    │   ├── all_quests_screen.dart        # Full quest/task list
    │   ├── boss_list_screen.dart         # Overview of bosses/goals
    │   ├── boss_detail_screen.dart       # Boss details & milestones
    │   └── add_boss_screen.dart          # Create/edit a boss
    └── widgets/                     # Reusable UI components
        ├── neo_button.dart               # Neobrutalist styled button
        ├── neo_card.dart                 # Neobrutalist card container
        ├── neo_input.dart                # Styled text input field
        ├── user_badge.dart               # User profile header / XP bar
        ├── home_app_bar.dart             # Home screen header
        ├── add_task_modal.dart           # Bottom sheet for adding tasks
        ├── edit_task_modal.dart          # Bottom sheet for editing tasks
        ├── record_session_modal.dart     # Bottom sheet for manual session logging
        ├── boss_detail_modal.dart        # Modal for boss details
        └── todo_item.dart                # Single quest/task list item
```

## 🧪 Development Notes

- Uses a local SQLite database with migration logic in `data/database`.
- Follows a "no direct DB in UI" rule: screens talk to viewmodels, which delegate to repositories/services.
- Includes helper utilities for generating test data (tasks, sessions, bosses, etc.) for development.

## 📚 References & Inspiration

- [Habitica](https://habitica.com)
- [Athenify](https://athenify.io)
- [Forest](https://forestapp.cc)
- [Focus Friend](https://www.theverge.com/2018/5/9/17325878/focus-friend-mac-app-productivity-gamification)

---
*Level up your focus today!* 🚀
