# TODO

## Environment

- [x] Restart Codex to refresh PATH/Git/Flutter environment.
- [x] Confirm `flutter --version` works outside the sandbox.
- [x] Confirm `dart --version` works.
- [x] Confirm `git --version` works.
- [x] Run `flutter doctor`.
- [ ] Generate platform directories with `flutter create --platforms=android,ios --project-name calorie_track .`.
- [x] Run `flutter pub get`.
- [x] Run `dart run build_runner build`.
- [x] Run `flutter analyze`.
- [x] Run `flutter devices`.
- [ ] Run `flutter run` when a device or emulator is available.
- [ ] Verify Android emulator or physical Android device.

## Project Foundation

- [x] Create `pubspec.yaml`.
- [x] Add requested dependencies.
- [x] Add requested dev dependencies.
- [x] Create `lib/` feature directory structure.
- [x] Implement `main.dart`.
- [x] Implement `app.dart`.
- [x] Implement Material 3 `AppTheme`.
- [x] Implement `MainShell` bottom navigation.
- [x] Add Dashboard screen.
- [x] Add Food Library screen placeholder.
- [x] Add History screen placeholder.
- [x] Add Reports screen placeholder.
- [x] Add Settings screen placeholder.
- [x] Implement Add Meal Record screen.
- [x] Add `pubspec.lock`.

## Database

- [x] Create drift table definitions:
  - `foods`
  - `meal_records`
  - `user_settings`
  - `weight_records`
- [x] Create `AppDatabase`.
- [x] Add migration strategy.
- [x] Add default user settings seeding.
- [x] Add default food seeding.
- [x] Generate drift code.
- [ ] Add migration tests before future schema changes.

## Data Layer

- [x] Implement Food Repository.
- [x] Implement Meal Record Repository.
- [x] Implement Settings Repository.
- [ ] Implement Weight Records Repository.
- [ ] Implement Reports Repository if chart logic grows beyond current meal repository method.

## State Management

- [x] Add database provider.
- [x] Add repository providers.
- [x] Add Dashboard data providers for today's records and total calories.
- [x] Add Add Meal Record form controller/provider.
- [ ] Add Food Library provider/controller.
- [ ] Add History provider/controller.
- [ ] Add Reports provider/controller.
- [ ] Add Settings provider/controller.

## Features

- [x] Implement Add Meal Record form.
- [x] Implement calorie auto-calculation.
- [x] Save meal records to local database.
- [x] Wire Dashboard to real local meal data.
- [ ] Implement edit meal record flow.
- [ ] Implement delete meal record flow.
- [ ] Implement Food Library list/search.
- [ ] Implement add/edit/delete food.
- [ ] Implement quick add / prefill from food.
- [ ] Implement History date list.
- [ ] Implement Day Detail screen.
- [ ] Implement Reports chart with real data.
- [ ] Implement daily calorie goal editing.
- [ ] Implement reminder toggles and time pickers.
- [ ] Implement local notification service.
- [ ] Implement reset all data flow.

## Quality

- [x] Add basic Add Meal Record form validation.
- [x] Add empty states for initial placeholder screens.
- [ ] Add error states for database failures.
- [ ] Add loading states for async data screens.
- [ ] Add basic tests for calorie calculation.
- [ ] Add basic tests for date key formatting.
- [ ] Run manual Android emulator smoke test.
- [ ] Commit current checkpoint changes.

## Current Critical Reminder

- [ ] There are uncommitted and untracked key changes. Commit or otherwise save them before resetting, deleting, or switching branches.
