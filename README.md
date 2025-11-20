# Focus Leveling: Study & Conquer ⚔️📚

This is a COMP3330 project from a HKU CS team
**Focus Leveling** is a gamified productivity application designed to help students to conquer their tasks and study sessions like an RPG hero. By turning to-do lists into quests and study time into XP, it transforms every tasks into an engaging adventure.

## 👥 Team

- **Luis**: Integration Engineer & MVVM Architecture on viewmodels
- **Bosco**: Backend Developer (Data, Models & SQLite)
- **John**: UI/UX Designer on views

## 🚀 Features

### 🎮 RPG Gamification

- **Level Up**: Earn XP for every completed task and study session. User can assign subjects to the task like academic, sports, etc, each subject has their own progress, for example earning enough xp on maths will make you a "Elite Maths Warrior" and so on.
- **Health System**: Missing deadlines or working for difficult task for long time without a break damages your health. Keep your HP high to maintain your streak!
- **Boss Battles**: Face off against the "Procrastination Demon". Defeat them by completing overdue tasks and maintaining consistency. And Bosses for long-term goals that are set by users, like "Mathematics Final Exam Boss", "Internship Interview Boss", "CS Project Boss" etc, defeating the boss will give you huge amount of coins and XP.
- **Stats & Attributes**: Track your progress in different areas (Intelligence, Discipline, etc.) based on the types of tasks you complete.
- **World Progression**: Unlock new areas with xp as you progress, and you can also spend coins to purchase weapons for your character or build houses in the areas.

### 📝 Quest Management (To-Do List)

- **Smart Prioritization**: Tasks are automatically sorted based on a smart algorithm that considers deadlines, difficulty, and estimated time.
- **Detailed Quests**: Add subjects, difficulty levels, and estimated durations to your tasks.
- **Categorization**: Tag tasks as Work, Study, Health, or Personal to track where you spend your energy.

### ⏱️ Focus Sessions

- **Live Timer**: Start a "Work Session" to track your focus time in real-time, with animation in the back of your character fighting with monsters.
- **Manual Recording**: Forgot to start the timer? Log past sessions manually to get credit for your hard work.
- **Break Reminders**: The app monitors your health and suggests breaks when you've been working too hard.

### 📊 Analytics & Insights

- **Dashboard**: Visualize your productivity with beautiful charts and graphs.
- **Calendar View**: Review your history and see your daily activity at a glance.
- **Streak Tracking**: Build daily and weekly streaks to earn bonus rewards.

## 🏗️ Architecture & Tech Stack

This project is built with **Flutter** and follows a clean **MVVM (Model-View-ViewModel)** architecture to ensure scalability and maintainability.

- **Frontend**: Flutter (Dart)
- **State Management**: Provider
- **Local Database**: SQLite (sqflite)
- **Architecture**: MVVM + Repository Pattern + Domain Logic Separation

### Project Structure

```
lib/
├── data/
│   ├── database/       # SQLite database helpers
│   ├── models/         # Data models (Todo, UserProfile, Session)
│   └── repository/     # Data access layer
├── domain/
│   └── logic/          # Pure business logic (XP calculation, Priority scoring)
├── viewmodels/         # State management and UI logic
└── views/
    ├── screens/        # Full-page screens (Home, Calendar, Analytics)
    └── widgets/        # Reusable UI components
```

## References

- [Habitica](https://habitica.com)
- [Athenify](https://athenify.io)
- [Forest](https://forestapp.cc)
- [Focus Friend](https://theverge.com)

---
*Level up your focus today!* 🚀
