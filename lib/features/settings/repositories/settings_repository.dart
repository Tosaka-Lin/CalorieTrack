import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class SettingsRepository {
  SettingsRepository(this._database);

  final AppDatabase _database;

  AppDatabase get database => _database;

  Future<UserSetting> getSettings() async {
    await initializeDefaultSettingsIfNeeded();
    return (_database.select(
      _database.userSettings,
    )..where((table) => table.id.equals(1))).getSingle();
  }

  Stream<UserSetting> watchSettings() {
    return (_database.select(
      _database.userSettings,
    )..where((table) => table.id.equals(1))).watchSingle();
  }

  Future<void> initializeDefaultSettingsIfNeeded() async {
    final existing = await (_database.select(
      _database.userSettings,
    )..where((table) => table.id.equals(1))).getSingleOrNull();

    if (existing != null) {
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    await _database
        .into(_database.userSettings)
        .insert(
          UserSettingsCompanion.insert(
            id: const Value(1),
            dailyCalorieGoal: const Value(1800),
            breakfastReminderEnabled: const Value(false),
            breakfastReminderTime: const Value('08:30'),
            lunchReminderEnabled: const Value(false),
            lunchReminderTime: const Value('12:30'),
            dinnerReminderEnabled: const Value(false),
            dinnerReminderTime: const Value('18:30'),
            summaryReminderEnabled: const Value(false),
            summaryReminderTime: const Value('21:30'),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<void> resetToDefaults() async {
    await _database.transaction(() async {
      await _database.delete(_database.mealRecords).go();
      await _database.delete(_database.foods).go();
      await _database.delete(_database.userSettings).go();
      await initializeDefaultSettingsIfNeeded();
    });
  }

  Future<int> updateDailyCalorieGoal(int goal) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (_database.update(
      _database.userSettings,
    )..where((table) => table.id.equals(1))).write(
      UserSettingsCompanion(
        dailyCalorieGoal: Value(goal),
        updatedAt: Value(now),
      ),
    );
  }

  Future<int> updateReminderSettings({
    bool? breakfastReminderEnabled,
    String? breakfastReminderTime,
    bool? lunchReminderEnabled,
    String? lunchReminderTime,
    bool? dinnerReminderEnabled,
    String? dinnerReminderTime,
    bool? summaryReminderEnabled,
    String? summaryReminderTime,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (_database.update(
      _database.userSettings,
    )..where((table) => table.id.equals(1))).write(
      UserSettingsCompanion(
        breakfastReminderEnabled: _optional(breakfastReminderEnabled),
        breakfastReminderTime: _optionalString(breakfastReminderTime),
        lunchReminderEnabled: _optional(lunchReminderEnabled),
        lunchReminderTime: _optionalString(lunchReminderTime),
        dinnerReminderEnabled: _optional(dinnerReminderEnabled),
        dinnerReminderTime: _optionalString(dinnerReminderTime),
        summaryReminderEnabled: _optional(summaryReminderEnabled),
        summaryReminderTime: _optionalString(summaryReminderTime),
        updatedAt: Value(now),
      ),
    );
  }

  Value<T> _optional<T>(T? value) {
    if (value == null) {
      return const Value.absent();
    }
    return Value(value);
  }

  Value<String> _optionalString(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return const Value.absent();
    }
    return Value(trimmed);
  }
}
