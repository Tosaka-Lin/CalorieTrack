# TODO

## Environment

- [ ] Restart Codex to refresh PATH/Git/Flutter environment.
- [ ] Confirm `flutter --version` works.
- [ ] Confirm `dart --version` works.
- [ ] Confirm `git --version` works.
- [ ] Run `flutter doctor`.
- [ ] Generate platform directories with `flutter create --platforms=android,ios --project-name calorie_track .`.
- [ ] Run `flutter pub get`.
- [ ] Run `dart run build_runner build --delete-conflicting-outputs`.
- [ ] Run `flutter analyze`.
- [ ] Run `flutter devices`.
- [ ] Run `flutter run` when a device or emulator is available.

## Project Foundation

- [x] Create `pubspec.yaml`.
- [x] Add requested dependencies.
- [x] Add requested dev dependencies.
- [x] Create `lib/` feature directory structure.
- [x] Implement `main.dart`.
- [x] Implement `app.dart`.
- [x] Implement base `AppTheme`.
- [x] Implement `MainShell` bottom navigation.
- [x] Add initial Dashboard screen.
- [x] Add initial Food Library screen.
- [x] Add initial History screen.
- [x] Add initial Reports screen.
- [x] Add initial Settings screen.
- [x] Add initial Add Diary Record screen placeholder.

## Database

- [ ] Create drift table definitions:
  - `foods`
  - `meal_records`
  - `user_settings`
  - `weight_records`
- [ ] Create `AppDatabase`.
- [ ] Add migration strategy.
- [ ] Add default user settings seeding.
- [ ] Add optional default food seeding.
- [ ] Generate drift code.

## Data Layer

- [ ] Implement Food DAO.
- [ ] Implement Meal Record DAO.
- [ ] Implement User Settings DAO.
- [ ] Implement Weight Records DAO.
- [ ] Implement Food Repository.
- [ ] Implement Diary Repository.
- [ ] Implement Settings Repository.
- [ ] Implement Reports Repository.

## State Management

- [ ] Add database provider.
- [ ] Add repository providers.
- [ ] Add Dashboard provider.
- [ ] Add Diary form provider.
- [ ] Add Food Library provider.
- [ ] Add History provider.
- [ ] Add Reports provider.
- [ ] Add Settings provider.

## Features

- [ ] Implement Add Diary Record form.
- [ ] Implement edit diary record flow.
- [ ] Implement delete diary record flow.
- [ ] Wire Dashboard to real data.
- [ ] Implement Food Library list/search.
- [ ] Implement add/edit/delete food.
- [ ] Implement quick add from food.
- [ ] Implement History date list.
- [ ] Implement Day Detail screen.
- [ ] Implement Reports chart with real data.
- [ ] Implement daily calorie goal editing.
- [ ] Implement reminder toggles and time pickers.
- [ ] Implement local notification service.
- [ ] Implement reset all data flow.

## Quality

- [ ] Add form validation.
- [ ] Add empty states for all data screens.
- [ ] Add error states for database failures.
- [ ] Add loading states for async screens.
- [ ] Add basic tests for calorie calculation.
- [ ] Add basic tests for date key formatting.
- [ ] Run manual Android emulator smoke test.

