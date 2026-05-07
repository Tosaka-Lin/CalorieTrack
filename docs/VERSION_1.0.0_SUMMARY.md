# CalorieTrack v1.0.0 Summary

## Version

- Version: 1.0.0
- Release tag: v1.0.0
- Platform package: Android APK
- Build mode: release

## Completed

- Food library, quick add, and food record flows.
- Diary meal record creation and editing screens.
- Dashboard, history, reports, and settings screens.
- Local Drift database integration with generated database code.
- Settings features for calorie goals, reminders, about, and reset data.
- Android release APK build completed successfully.

## Android Desugaring

The Android app uses Kotlin Gradle DSL in `android/app/build.gradle.kts`.
Core library desugaring is enabled for compatibility with `flutter_local_notifications`.

- `compileOptions.isCoreLibraryDesugaringEnabled = true`
- `sourceCompatibility = JavaVersion.VERSION_1_8`
- `targetCompatibility = JavaVersion.VERSION_1_8`
- `kotlinOptions.jvmTarget = JavaVersion.VERSION_1_8.toString()`
- `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`

The dependency is set to `2.1.4` because the current `flutter_local_notifications` dependency requires `desugar_jdk_libs` version `2.1.4` or newer.

## APK Output

- Build output: `build/app/outputs/flutter-apk/app-release.apk`
- Release copy: `release/CalorieTrack-v1.0.0.apk`

APK files are release artifacts and are ignored by Git through `release/*.apk`.

## Known Issues

- The release build currently signs with the debug signing config.
- Java 8 source and target compatibility produce deprecation warnings on newer JDKs.
- Further device-level smoke testing is still recommended before distribution.

## Next Plan

- Configure a production Android application ID and release signing key.
- Add version metadata management for future releases.
- Expand widget and integration test coverage for core user flows.
- Prepare store or direct distribution checklist after device testing.
