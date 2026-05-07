# CalorieTrack Test Checklist

## Automated Tests

Run all tests:

```powershell
D:\dev\flutter\bin\flutter.bat test
```

Note: this project depends on drift/sqlite3, so `flutter test` may prepare the
`sqlite3.x64.windows.dll` native asset on Windows even when running tests that do
not directly touch the repository. If the automatic download is blocked,
install/provide the sqlite3 native library first, then rerun the test command.

Run the logic-focused tests without the repository test:

```powershell
D:\dev\flutter\bin\flutter.bat test test\features\diary\calorie_math_test.dart test\features\diary\date_format_test.dart test\features\diary\meal_record_form_validator_test.dart test\features\reports\report_stats_test.dart
```

Run static analysis:

```powershell
D:\dev\flutter\bin\flutter.bat analyze
```

## Unit Test Structure

- `test/features/diary/calorie_math_test.dart`
  - calorie auto-calculation
  - remaining daily calories
- `test/features/diary/date_format_test.dart`
  - `yyyy-MM-dd` record date formatting
- `test/features/diary/meal_record_repository_test.dart`
  - insert/query/update/delete meal records with an in-memory drift database
- `test/features/diary/meal_record_form_validator_test.dart`
  - required food name
  - positive amount/calories/total
- `test/features/reports/report_stats_test.dart`
  - average, highest, lowest, reached days, over-target days, under-target days

## Manual Test Checklist

- [ ] First launch app on a clean install.
- [ ] Confirm default settings initialize with daily goal `1800 kcal`.
- [ ] Confirm default food library initializes with common foods.
- [ ] Add one meal record from Dashboard.
- [ ] Confirm total calories auto-calculate after amount and calories-per-100 are entered.
- [ ] Confirm Dashboard consumed and remaining calories update after save.
- [ ] Modify daily calorie goal in Settings.
- [ ] Confirm Dashboard and Reports use the new daily goal.
- [ ] Open a saved meal record and delete it.
- [ ] Confirm Dashboard and History update after deletion.
- [ ] Open History and verify the latest 30 days appear, including days with `0 kcal`.
- [ ] Open a day detail page and verify records are grouped by meal type.
- [ ] Open Reports and verify the chart renders with the selected range.
- [ ] Switch Reports between 7 days and 30 days.
- [ ] Turn on a breakfast/lunch/dinner/summary reminder and choose a time.
- [ ] Turn off the reminder and confirm the setting persists.
- [ ] Reset all data from Settings after confirming the dialog.
- [ ] Confirm meal records are cleared.
- [ ] Confirm foods and default settings are restored after reset.
