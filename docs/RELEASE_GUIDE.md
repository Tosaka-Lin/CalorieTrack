# CalorieTrack Android and iOS Release Guide

This guide assumes the Flutter app source is ready and that platform folders
exist. This repository currently may not include `android/` and `ios/`; generate
them before following platform-specific steps:

```powershell
D:\dev\flutter\bin\flutter.bat create --platforms=android,ios --project-name calorie_track .
```

Use a clean git checkpoint before changing platform files.

## Android Release

### 1. App name

Edit:

```text
android/app/src/main/AndroidManifest.xml
```

Set the launcher label:

```xml
<application
    android:label="CalorieTrack"
    android:name="${applicationName}"
    android:icon="@mipmap/ic_launcher">
```

If Flutter generated localized Android resources, you can also define:

```text
android/app/src/main/res/values/strings.xml
```

```xml
<resources>
    <string name="app_name">CalorieTrack</string>
</resources>
```

Then reference `android:label="@string/app_name"`.

### 2. Package name / applicationId

Choose a reverse-DNS package name, for example:

```text
com.example.calorietrack
```

For a real release, replace `example` with your own domain or organization.

Edit:

```text
android/app/build.gradle
```

Set:

```gradle
android {
    namespace "com.example.calorietrack"

    defaultConfig {
        applicationId "com.example.calorietrack"
    }
}
```

Also update Kotlin/Java package paths if Flutter generated Android source under
the old package.

### 3. App icon

Replace launcher icons under:

```text
android/app/src/main/res/mipmap-*/
```

Recommended workflow:

1. Prepare a high-resolution square icon source, usually `1024x1024`.
2. Generate adaptive Android icons with Android Studio Image Asset or a trusted
   icon generation tool.
3. Confirm `android:icon="@mipmap/ic_launcher"` and, if generated,
   `android:roundIcon="@mipmap/ic_launcher_round"`.

### 4. Permissions

CalorieTrack stores data locally and uses local notifications. Configure only
the permissions actually needed.

Edit:

```text
android/app/src/main/AndroidManifest.xml
```

For Android 13+ notification permission:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

If you later switch to exact alarm scheduling, review whether you need exact
alarm permissions. The current app uses inexact scheduling, so avoid adding
unneeded alarm permissions.

No internet permission is required for the current local-first MVP unless you
add cloud sync or remote services later.

### 5. Generate release keystore

Store keystores outside source control. Example:

```powershell
keytool -genkey -v `
  -keystore "$env:USERPROFILE\upload-keystore.jks" `
  -storetype JKS `
  -keyalg RSA `
  -keysize 2048 `
  -validity 10000 `
  -alias upload
```

Create:

```text
android/key.properties
```

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=C:\\Users\\YOUR_USER\\upload-keystore.jks
```

Add to `.gitignore` if not already ignored:

```gitignore
android/key.properties
*.jks
*.keystore
```

### 6. Configure signingConfig

Edit:

```text
android/app/build.gradle
```

Add before `android { ... }`:

```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}
```

Inside `android { ... }`:

```gradle
signingConfigs {
    release {
        keyAlias keystoreProperties['keyAlias']
        keyPassword keystoreProperties['keyPassword']
        storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
        storePassword keystoreProperties['storePassword']
    }
}

buildTypes {
    release {
        signingConfig signingConfigs.release
        minifyEnabled false
        shrinkResources false
    }
}
```

### 7. Build APK

```powershell
D:\dev\flutter\bin\flutter.bat clean
D:\dev\flutter\bin\flutter.bat pub get
D:\dev\flutter\bin\flutter.bat build apk --release
```

Output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### 8. Build App Bundle

Google Play prefers Android App Bundle for distribution.

```powershell
D:\dev\flutter\bin\flutter.bat build appbundle --release
```

Output:

```text
build/app/outputs/bundle/release/app-release.aab
```

## iOS Release

### 1. Bundle Identifier

Open:

```text
ios/Runner.xcworkspace
```

In Xcode:

1. Select `Runner`.
2. Select target `Runner`.
3. Open `Signing & Capabilities`.
4. Set Bundle Identifier, for example:

```text
com.example.calorietrack
```

Use your real organization/domain for production. The iOS Bundle Identifier
must match the identifier configured in Apple Developer and App Store Connect.

### 2. App name

Edit:

```text
ios/Runner/Info.plist
```

Set:

```xml
<key>CFBundleDisplayName</key>
<string>CalorieTrack</string>
```

You can also set the display name from Xcode under target build settings.

### 3. Notification permission

iOS notification authorization is requested at runtime. The system permission
dialog is controlled by iOS, so explain reminder usage in the app UI before
requesting permission, for example in Settings near the reminder controls:

```text
CalorieTrack uses local notifications only to remind you to record meals and review your day.
```

The current reminders are local notifications. Do not add remote notification
capabilities unless push notifications are implemented.

### 4. App icon

Replace icons in the Xcode asset catalog:

```text
ios/Runner/Assets.xcassets/AppIcon.appiconset
```

Recommended workflow:

1. Prepare a `1024x1024` App Store icon.
2. Generate all required iOS icon sizes.
3. Replace the files in `AppIcon.appiconset`.
4. Confirm the asset catalog has no missing icon warnings in Xcode.

### 5. Build iOS

On macOS with Xcode installed:

```bash
flutter clean
flutter pub get
flutter build ios --release
```

If code signing is not configured yet, use:

```bash
flutter build ios --release --no-codesign
```

Then sign/archive in Xcode.

### 6. Xcode Archive

In Xcode:

1. Open `ios/Runner.xcworkspace`.
2. Select a real device or `Any iOS Device`.
3. Select `Product > Archive`.
4. Wait for Organizer to open.
5. Validate the archive.
6. Distribute to App Store Connect.
7. Complete metadata, privacy, screenshots, age rating, and review notes.

## Privacy Compliance

### Data behavior

CalorieTrack V1 is local-first:

- No account system.
- No cloud sync.
- No backend server.
- No analytics SDK.
- No advertising SDK.
- Meal records, food library entries, calorie goals, and reminder settings are
  stored locally on the user's device.
- Local notifications are scheduled on the device.

If future versions add cloud sync, analytics, crash reporting, ads, or account
login, update the privacy policy and store privacy declarations before release.

### Privacy policy template

```text
Privacy Policy for CalorieTrack

Effective date: YYYY-MM-DD

CalorieTrack is a local-first meal logging and calorie tracking app.

Information We Store
CalorieTrack stores meal records, food library entries, calorie goals, and
reminder settings locally on your device.

Information We Collect
CalorieTrack does not collect, transmit, sell, or share personal data. The app
does not require an account and does not upload your meal records to a server.

Notifications
If you enable reminders, CalorieTrack schedules local notifications on your
device. These notifications are used only for meal reminders and daily summary
reminders.

Data Sharing
We do not share your data with third parties.

Data Deletion
You can delete records manually or use the reset feature in Settings to clear
local app data.

Health and Medical Disclaimer
CalorieTrack is not a medical device and does not provide medical advice.
Calorie and nutrition data are estimates for general reference only. Consult a
qualified healthcare professional before making health, diet, or treatment
decisions.

Contact
For privacy questions, contact: YOUR_CONTACT_EMAIL
```

## Store Listing Copy

### Short description

```text
Local-first calorie tracking and meal logging.
```

### App introduction

```text
CalorieTrack helps you record meals, manage a daily calorie goal, and review
your intake trends without creating an account. Your food library, meal records,
settings, and reminders stay on your device.
```

### Feature highlights

```text
- Set a daily calorie goal
- Log breakfast, lunch, dinner, and snacks
- Save common foods for faster entry
- Auto-calculate calories from amount and calories per 100 g/ml
- Review recent history by day
- View 7-day and 30-day calorie trends
- Configure local meal and summary reminders
- Reset local data at any time
- No login, no cloud sync, no server required
```

### Disclaimer

```text
CalorieTrack is for general meal logging and calorie reference only. It is not a
medical app and does not provide medical advice. Calorie and nutrition values may
be estimates and can vary by brand, preparation method, and serving size. Always
consult a qualified healthcare professional before making health, diet, or
treatment decisions.
```

### Review notes

```text
CalorieTrack stores user-entered meal data locally on device. No login is
required. Local notifications are used only when the user enables meal or daily
summary reminders in Settings.
```

## Pre-release Checklist

- [ ] Generate `android/` and `ios/` platform folders if missing.
- [ ] Set Android `applicationId` and namespace.
- [ ] Set iOS Bundle Identifier.
- [ ] Replace Android and iOS app icons.
- [ ] Configure Android notification permission.
- [ ] Confirm iOS notification permission flow.
- [ ] Create and securely store Android release keystore.
- [ ] Configure Android signing.
- [ ] Run `flutter analyze`.
- [ ] Run `flutter test` after sqlite3 native test dependencies are available.
- [ ] Run Android release build.
- [ ] Run iOS release build on macOS.
- [ ] Test a clean install.
- [ ] Test default food and settings initialization.
- [ ] Test adding, editing, and deleting meal records.
- [ ] Test local reminders.
- [ ] Test reset data.
- [ ] Prepare privacy policy URL.
- [ ] Prepare screenshots and store listing text.

## Official References

- Flutter Android deployment: https://docs.flutter.dev/deployment/android
- Android app signing: https://developer.android.com/studio/publish/app-signing
- Android App Bundles: https://developer.android.com/guide/app-bundle
- Apple Bundle Identifier: https://developer.apple.com/documentation/bundleresources/information-property-list/cfbundleidentifier
- Apple notification permission: https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications
- Apple app icons: https://developer.apple.com/design/human-interface-guidelines/app-icons/
