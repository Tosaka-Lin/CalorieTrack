import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Foods extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get brand => text().nullable()();
  TextColumn get unit => text().withDefault(const Constant('g'))();
  RealColumn get caloriesPer100 => real()();
  RealColumn get protein => real().nullable()();
  RealColumn get carbs => real().nullable()();
  RealColumn get fat => real().nullable()();
  RealColumn get defaultAmount => real().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

class MealRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get foodId => integer().nullable().references(Foods, #id)();
  TextColumn get foodName => text()();
  TextColumn get mealType => text()();
  RealColumn get amount => real()();
  TextColumn get unit => text().withDefault(const Constant('g'))();
  RealColumn get caloriesPer100 => real()();
  RealColumn get proteinPer100 => real().nullable()();
  IntColumn get totalCalories => integer()();
  RealColumn get totalProtein => real().nullable()();
  TextColumn get recordDate => text().named('record_date')();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

class UserSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get dailyCalorieGoal =>
      integer().withDefault(const Constant(1800))();
  BoolColumn get breakfastReminderEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get breakfastReminderTime =>
      text().withDefault(const Constant('08:30'))();
  BoolColumn get lunchReminderEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get lunchReminderTime =>
      text().withDefault(const Constant('12:30'))();
  BoolColumn get dinnerReminderEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get dinnerReminderTime =>
      text().withDefault(const Constant('18:30'))();
  BoolColumn get summaryReminderEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get summaryReminderTime =>
      text().withDefault(const Constant('21:30'))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class WeightRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get recordDate => text().named('record_date').unique()();
  RealColumn get weightKg => real()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

@DriftDatabase(tables: [Foods, MealRecords, UserSettings, WeightRecords])
final class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'calorie_track'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(foods, foods.brand);
        await m.addColumn(foods, foods.protein);
        await m.addColumn(foods, foods.carbs);
        await m.addColumn(foods, foods.fat);
      }
      if (from < 3) {
        await m.addColumn(mealRecords, mealRecords.proteinPer100);
        await m.addColumn(mealRecords, mealRecords.totalProtein);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
