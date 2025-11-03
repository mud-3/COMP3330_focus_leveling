# Focus Leveling

Focus Leveling is a productivity app designed to help you manage your tasks, track your progress, and optimize your work sessions using smart suggestions and a calendar view. Built with Flutter, it features:

## Features
- **Smart Task Suggestions:** Get recommended tasks based on your available time and priority.
- **Work Session Timer:** Start focused work sessions and automatically mark tasks as completed when finished.
- **Progress Calendar:** Visualize your completed tasks on a calendar to track your productivity over time.
- **To-Do Checklist:** Add, edit, and complete tasks with priority and estimated time.
- **Persistent Storage:** All tasks and progress are saved locally using SQLite.

## Screenshots
*Add screenshots here if available*

## Getting Started

### Prerequisites
- [Flutter](https://flutter.dev/docs/get-started/install) SDK
- Android Studio or VS Code

### Installation
1. Clone the repository:
   ```sh
   git clone <your-repo-url>
   cd focus_leveling
   ```
2. Install dependencies:
   ```sh
   flutter pub get
   ```
3. Run the app:
   ```sh
   flutter run
   ```

## Project Structure
- `lib/`
  - `main.dart`: App entry point
  - `model/`: Data models and database helper
  - `view/`: UI screens (Home, Calendar, To-Do List, Work Session)
  - `viewmodel/`: State management logic
- `android/`: Android platform files
- `test/`: Widget and unit tests

## Contributing
Pull requests are welcome! For major changes, please open an issue first to discuss what you would like to change.

## License
This project is licensed under the MIT License.

---

*Focus Leveling helps you work smarter, not harder. Stay productive and track your progress every day!*
