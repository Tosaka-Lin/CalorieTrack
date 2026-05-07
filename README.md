# CalorieTrack

CalorieTrack is a local-first Flutter app for personal meal logging and calorie management.

## Features

- Log meals by breakfast, lunch, dinner, and snack.
- Add records from the dashboard meal sections with the meal type preselected.
- Search the food library while adding a meal to fill calories, protein, unit, and default amount.
- Track daily calories and protein intake.
- Review history and basic reports locally on device.

## Run

```bash
flutter pub get
dart run build_runner build
flutter run
```

## Release

Current version: `0.2.0+2`.

Before creating a release, run:

```bash
flutter analyze
flutter test
flutter build apk
```
