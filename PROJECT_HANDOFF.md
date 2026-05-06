# CalorieTrack Project Handoff

## Project Goal

CalorieTrack is a local-first Flutter mobile app for personal meal logging and calorie management.

MVP goals:

- Set a daily calorie goal.
- Log food intake for breakfast, lunch, dinner, and snacks.
- Manually enter food name, amount, unit, calories per 100g/ml, and total calories.
- Maintain a reusable food library.
- Show today's consumed calories, remaining calories, and progress.
- Browse historical meal records.
- View calorie trends by day and week.
- Use local notifications for meal and summary reminders.
- Store data locally first.
- No login, cloud sync, or server in V1.

## Tech Stack

- Flutter
- Dart
- Riverpod
- drift for SQLite
- drift_flutter
- flutter_local_notifications
- timezone
- fl_chart
- intl
- shared_preferences
- uuid

## Completed

The initial Flutter source structure has been created under `D:\CalorieTrack`.

Created files:

- `pubspec.yaml`
- `analysis_options.yaml`
- `.gitignore`
- `README.md`
- `lib/main.dart`
- `lib/app.dart`
- `lib/core/theme/app_theme.dart`
- `lib/shared/widgets/main_shell.dart`
- `lib/shared/widgets/empty_state.dart`
- `lib/shared/widgets/error_state.dart`
- `lib/shared/widgets/loading_view.dart`
- `lib/features/dashboard/screens/dashboard_screen.dart`
- `lib/features/diary/screens/diary_entry_form_screen.dart`
- `lib/features/food/screens/food_library_screen.dart`
- `lib/features/history/screens/history_screen.dart`
- `lib/features/reports/screens/reports_screen.dart`
- `lib/features/settings/screens/settings_screen.dart`

Created directory structure:

- `lib/core/constants`
- `lib/core/theme`
- `lib/core/utils`
- `lib/core/database`
- `lib/core/notifications`
- `lib/features/dashboard/screens`
- `lib/features/dashboard/widgets`
- `lib/features/dashboard/providers`
- `lib/features/diary/screens`
- `lib/features/diary/widgets`
- `lib/features/diary/providers`
- `lib/features/diary/repositories`
- `lib/features/food/screens`
- `lib/features/food/widgets`
- `lib/features/food/providers`
- `lib/features/food/repositories`
- `lib/features/history/screens`
- `lib/features/history/widgets`
- `lib/features/history/providers`
- `lib/features/reports/screens`
- `lib/features/reports/widgets`
- `lib/features/reports/providers`
- `lib/features/settings/screens`
- `lib/features/settings/widgets`
- `lib/features/settings/providers`
- `lib/features/settings/repositories`
- `lib/shared/widgets`
- `lib/shared/models`

Implemented:

- App entry with `ProviderScope`.
- Material 3 light theme with soft green / blue-green palette.
- Bottom navigation shell with five tabs:
  - Home
  - Food
  - History
  - Reports
  - Settings
- Initial Dashboard screen.
- Initial Food Library empty state.
- Initial History empty state.
- Initial Reports screen with placeholder `fl_chart` chart.
- Initial Settings screen with goal, reminders, reset, and about placeholders.
- Basic shared empty, error, and loading widgets.

## Not Completed

Flutter platform directories have not been generated yet:

- `android/`
- `ios/`
- optional desktop/web platform folders

The following have not been implemented yet:

- drift database tables.
- DAO classes.
- Repository implementations.
- Riverpod providers for real data.
- Add/edit diary record form logic.
- Food library CRUD.
- History detail screen.
- Reports backed by real SQLite data.
- Settings persistence.
- Local notification scheduling.
- Reset data flow.
- Tests.
- Build verification.

## Current Environment Issue

During the previous session, this Codex process did not see Flutter or Dart in PATH:

- `flutter --version` failed with command not found.
- `dart --version` failed with command not found.

Flutter was found at:

```text
D:\dev\flutter\bin\flutter.bat
```

Directly running `D:\dev\flutter\bin\flutter.bat --version` timed out twice.

Inspection showed:

- Flutter SDK exists at `D:\dev\flutter`.
- Dart SDK exists under Flutter cache.
- Flutter bundled Git exists at `D:\dev\flutter\bin\mingit\cmd\git.exe`.
- System-level `git` was not visible in this Codex process.

The user requested a pause and Codex restart to refresh PATH/Git/Flutter environment.

Important: do not delete files or run Flutter commands before the restart unless explicitly asked.

## Next Recommended Steps After Restart

1. Verify environment:

```bash
flutter --version
dart --version
git --version
flutter doctor
```

2. Generate Flutter platform files in the existing project root:

```bash
flutter create --platforms=android,ios --project-name calorie_track .
```

3. Fetch dependencies:

```bash
flutter pub get
```

4. Run code generation:

```bash
dart run build_runner build --delete-conflicting-outputs
```

5. Analyze:

```bash
flutter analyze
```

6. List devices:

```bash
flutter devices
```

7. Run app:

```bash
flutter run
```

## Suggested Development Continuation

After environment verification, continue with:

1. Implement drift database in `lib/core/database`.
2. Implement shared models for meal type, food unit, summaries, and reports.
3. Implement diary repositories and providers.
4. Wire Dashboard to real local data.
5. Implement Add Diary Record screen.
6. Implement Food Library CRUD.
7. Implement History and Day Detail.
8. Implement Reports.
9. Implement Settings persistence and local notifications.

