# CalorieTrack Project Handoff

## Project Goal

CalorieTrack is a local-first Flutter mobile app for personal meal logging and calorie management.

MVP goals:

- Set a daily calorie goal.
- Log food intake for breakfast, lunch, dinner, and snacks.
- Manually enter food name, amount, unit, calories per 100g/ml, total calories, note, and date.
- Maintain a reusable food library.
- Show today's consumed calories, remaining calories, progress, and meal sections.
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

## Environment Status

Flutter SDK path:

```text
D:\dev\flutter\bin\flutter.bat
```

Current verified tools:

- `git --version`: `2.54.0.windows.1`
- Flutter works when run outside the Codex sandbox:
  - Flutter `3.41.9`
  - Dart `3.11.5`
  - DevTools `2.54.2`
- `flutter doctor` completed.
  - Android toolchain OK.
  - Chrome/web OK.
  - Connected devices OK.
  - Visual Studio missing; this only blocks Windows desktop builds.
  - `NO_PROXY` is not set; this is a proxy warning.

Important environment note:

- Running Flutter/Dart wrappers inside the Codex sandbox can hang or fail because the sandbox user cannot write to `D:\dev\flutter\bin\cache\lockfile` and Flutter SDK ownership triggers Git safe-directory checks.
- Use the absolute Flutter SDK path and run Flutter/Dart commands outside the sandbox when needed.

## Current Project Structure

The app source lives under `D:\CalorieTrack`.

Notable files now present:

- `pubspec.yaml`
- `pubspec.lock`
- `.flutter-plugins-dependencies`
- `analysis_options.yaml`
- `lib/main.dart`
- `lib/app.dart`
- `lib/core/theme/app_theme.dart`
- `lib/core/database/app_database.dart`
- `lib/core/database/app_database.g.dart`
- `lib/core/database/database_provider.dart`
- `lib/shared/models/meal_type.dart`
- `lib/shared/widgets/main_shell.dart`
- `lib/shared/widgets/empty_state.dart`
- `lib/shared/widgets/error_state.dart`
- `lib/shared/widgets/loading_view.dart`
- `lib/features/dashboard/screens/dashboard_screen.dart`
- `lib/features/diary/screens/add_meal_record_screen.dart`
- `lib/features/diary/screens/diary_entry_form_screen.dart`
- `lib/features/diary/providers/add_meal_record_controller.dart`
- `lib/features/diary/providers/meal_record_repository_provider.dart`
- `lib/features/diary/repositories/meal_record_repository.dart`
- `lib/features/food/providers/food_repository_provider.dart`
- `lib/features/food/repositories/food_repository.dart`
- `lib/features/food/screens/food_library_screen.dart`
- `lib/features/history/screens/history_screen.dart`
- `lib/features/reports/screens/reports_screen.dart`
- `lib/features/settings/providers/settings_repository_provider.dart`
- `lib/features/settings/repositories/settings_repository.dart`
- `lib/features/settings/screens/settings_screen.dart`

Platform directories have still not been generated:

- No `android/`
- No `ios/`
- No web/desktop folders

## Completed This Round

### Theme And Navigation

- Implemented Material 3 global light theme.
- Set a fresh green / blue-green palette.
- Implemented `MainShell` with `NavigationBar`.
- Bottom tabs:
  - `今日`
  - `记录`
  - `食物`
  - `统计`
  - `设置`
- Uses `IndexedStack` to preserve tab state.
- Fixed broken Chinese strings in the touched placeholder screens.

### Database Layer

- Implemented drift database in `lib/core/database/app_database.dart`.
- Generated `lib/core/database/app_database.g.dart`.
- Defined tables:
  - `Foods`
  - `MealRecords`
  - `UserSettings`
  - `WeightRecords`
- `MealRecords.recordDate` and `WeightRecords.recordDate` map to database column `record_date`.
- Date keys use `yyyy-MM-dd`.
- Added migration strategy with `createAll()` and `PRAGMA foreign_keys = ON`.
- Added `database_provider.dart`.

### Repositories And Providers

- Implemented `FoodRepository`:
  - `watchFoods()`
  - `searchFoods(String keyword)`
  - `insertFood(...)`
  - `updateFood(...)`
  - `deleteFood(int id)`
  - `seedDefaultFoodsIfNeeded()`
- Implemented `MealRecordRepository`:
  - `watchRecordsByDate(String date)`
  - `getRecordsByDate(String date)`
  - `watchTotalCaloriesByDate(String date)`
  - `getTotalCaloriesByDate(String date)`
  - `insertMealRecord(...)`
  - `updateMealRecord(...)`
  - `deleteMealRecord(int id)`
  - `getDailyCaloriesBetween(DateTime start, DateTime end)`
  - `formatRecordDate(DateTime date)`
- Implemented `SettingsRepository`:
  - `getSettings()`
  - `watchSettings()`
  - `initializeDefaultSettingsIfNeeded()`
  - `updateDailyCalorieGoal(int goal)`
  - `updateReminderSettings(...)`
- Added repository providers for food, meal records, and settings.
- Added stream providers for records by date, total calories by date, and user settings.

### Startup Initialization

- `main.dart` creates one `AppDatabase`.
- Initializes default settings before `runApp`.
- Seeds default foods before `runApp`.
- Injects the same database instance into Riverpod with `appDatabaseProvider.overrideWithValue(database)`.

Default foods:

- 米饭
- 鸡蛋
- 牛奶
- 鸡胸肉
- 苹果
- 香蕉
- 面条
- 牛肉
- 豆腐
- 酸奶

### Add Meal Record

- Implemented `AddMealRecordScreen`.
- Added `AddMealRecordController` with independent form state.
- Supports:
  - meal type: `breakfast`, `lunch`, `dinner`, `snack`
  - food name
  - amount
  - unit: `g`, `ml`, `份`, `个`
  - calories per 100g/ml
  - total calories
  - optional note
  - record date, default today
- Uses `SegmentedButton` for meal type.
- Uses cards for food/date/note/result sections.
- Uses numeric keyboards and input formatters.
- Uses `showDatePicker`.
- Auto-calculates `totalCalories = amount * caloriesPer100 / 100`.
- If total calories is manually edited, manual value wins.
- Validates required and positive fields.
- Saves into `meal_records`.
- Shows SnackBar on success or validation error.
- Returns to home after save.

### Dashboard Data Wiring

- Dashboard is now a `ConsumerWidget`.
- Watches today's records and total calories.
- Watches user settings for daily calorie goal.
- Shows today's consumed calories, remaining calories, progress, and meal cards.
- Meal cards show records for each meal type.
- FAB opens `AddMealRecordScreen`.
- After saving a meal record, dashboard updates via drift streams.

## Verification Completed

Commands run successfully:

```powershell
D:\dev\flutter\bin\flutter.bat pub get
D:\dev\flutter\bin\dart.bat run build_runner build --delete-conflicting-outputs
D:\dev\flutter\bin\flutter.bat analyze
```

Latest `flutter analyze` result:

```text
No issues found!
```

Note:

- Current `build_runner` prints that `--delete-conflicting-outputs` has been removed and ignored. Use `dart run build_runner build` going forward.

## Current Git Status

Branch:

```text
master
```

There are many uncommitted changes. These are important and should be committed or otherwise saved before risky work.

Modified tracked files include:

- `lib/core/theme/app_theme.dart`
- `lib/features/dashboard/screens/dashboard_screen.dart`
- `lib/features/diary/screens/diary_entry_form_screen.dart`
- `lib/features/food/screens/food_library_screen.dart`
- `lib/features/history/screens/history_screen.dart`
- `lib/features/reports/screens/reports_screen.dart`
- `lib/features/settings/screens/settings_screen.dart`
- `lib/main.dart`
- `lib/shared/widgets/empty_state.dart`
- `lib/shared/widgets/error_state.dart`
- `lib/shared/widgets/loading_view.dart`
- `lib/shared/widgets/main_shell.dart`

Untracked files include:

- `.flutter-plugins-dependencies`
- `pubspec.lock`
- `lib/core/database/app_database.dart`
- `lib/core/database/app_database.g.dart`
- `lib/core/database/database_provider.dart`
- `lib/features/diary/providers/add_meal_record_controller.dart`
- `lib/features/diary/providers/meal_record_repository_provider.dart`
- `lib/features/diary/repositories/meal_record_repository.dart`
- `lib/features/diary/screens/add_meal_record_screen.dart`
- `lib/features/food/providers/food_repository_provider.dart`
- `lib/features/food/repositories/food_repository.dart`
- `lib/features/settings/providers/settings_repository_provider.dart`
- `lib/features/settings/repositories/settings_repository.dart`
- `lib/shared/models/meal_type.dart`

## Current Unresolved Issues

- Platform directories have not been generated.
- Android emulator or physical Android device has not been verified; `flutter devices` showed Windows, Chrome, and Edge only.
- App has not been run in an emulator/device after database and Add Meal Record work.
- `AddMealRecordScreen` does not yet prefill from food library search/selection.
- Food library CRUD UI is not implemented.
- History screen is still placeholder.
- Reports screen still uses placeholder chart data.
- Settings UI is not wired to persistence beyond repository availability.
- Reminder scheduling and notification service are not implemented.
- Edit/delete meal record flows are not implemented.
- Reset all data flow is not implemented.
- Tests have not been added.
- Visual Studio is not installed, so Windows desktop builds are blocked.
- Flutter commands may need sandbox escalation / outside-sandbox execution due SDK cache permissions.

## Next Recommended Work

Continue from Food Library and History wiring:

1. Implement Food Library list/search using `FoodRepository.watchFoods()` and `searchFoods()`.
2. Implement add/edit/delete food UI.
3. Add quick-add or prefill flow from Food Library to `AddMealRecordScreen`.
4. Implement History screen by date using `MealRecordRepository`.
5. Implement Day Detail screen with edit/delete record actions.
6. Wire Reports chart to `getDailyCaloriesBetween`.
7. Wire Settings screen to `SettingsRepository`.
8. Add tests for calorie calculation and `yyyy-MM-dd` formatting.
9. Generate platform directories and run the app on Android.

## Local Commands Needed

Use absolute Flutter path if PATH is unreliable:

```powershell
D:\dev\flutter\bin\flutter.bat doctor
D:\dev\flutter\bin\flutter.bat create --platforms=android,ios --project-name calorie_track .
D:\dev\flutter\bin\flutter.bat pub get
D:\dev\flutter\bin\dart.bat run build_runner build
D:\dev\flutter\bin\flutter.bat analyze
D:\dev\flutter\bin\flutter.bat devices
D:\dev\flutter\bin\flutter.bat run
```

Recommended before continuing risky work:

```powershell
git status
git add .
git commit -m "Implement local database and add meal record flow"
```
