import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../models/daily_calories_summary.dart';
import '../utils/record_date_formatter.dart' as record_date_formatter;

class DailyCalories {
  const DailyCalories({required this.date, required this.totalCalories});

  final String date;
  final int totalCalories;
}

class MealRecordRepository {
  MealRecordRepository(this._database);

  final AppDatabase _database;

  Stream<List<MealRecord>> watchRecordsByDate(String date) {
    final query = _recordsByDateQuery(date);
    return query.watch();
  }

  Future<List<MealRecord>> getRecordsByDate(String date) {
    final query = _recordsByDateQuery(date);
    return query.get();
  }

  Stream<List<MealRecord>> watchRecordsBetween(DateTime start, DateTime end) {
    final startKey = formatRecordDate(start);
    final endKey = formatRecordDate(end);
    final query = _database.select(_database.mealRecords)
      ..where((table) => table.recordDate.isBetweenValues(startKey, endKey))
      ..orderBy([
        (table) => OrderingTerm.desc(table.recordDate),
        (table) => OrderingTerm.asc(table.createdAt),
      ]);
    return query.watch();
  }

  Stream<int> watchTotalCaloriesByDate(String date) {
    return watchRecordsByDate(date).map(_sumCalories);
  }

  Stream<double> watchTotalProteinByDate(String date) {
    return watchRecordsByDate(date).map(_sumProtein);
  }

  Future<int> getTotalCaloriesByDate(String date) async {
    final records = await getRecordsByDate(date);
    return _sumCalories(records);
  }

  Future<double> getTotalProteinByDate(String date) async {
    final records = await getRecordsByDate(date);
    return _sumProtein(records);
  }

  Future<int> insertMealRecord({
    int? foodId,
    required String foodName,
    required String mealType,
    required double amount,
    required String unit,
    required double caloriesPer100,
    double? proteinPer100,
    required int totalCalories,
    double? totalProtein,
    required String recordDate,
    String? note,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _database
        .into(_database.mealRecords)
        .insert(
          MealRecordsCompanion.insert(
            foodId: Value(foodId),
            foodName: foodName.trim(),
            mealType: mealType,
            amount: amount,
            unit: Value(unit.trim()),
            caloriesPer100: caloriesPer100,
            proteinPer100: Value(proteinPer100),
            totalCalories: totalCalories,
            totalProtein: Value(totalProtein),
            recordDate: recordDate,
            note: Value(_nullIfBlank(note)),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<int> updateMealRecord({
    required int id,
    int? foodId,
    required String foodName,
    required String mealType,
    required double amount,
    required String unit,
    required double caloriesPer100,
    double? proteinPer100,
    required int totalCalories,
    double? totalProtein,
    required String recordDate,
    String? note,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (_database.update(
      _database.mealRecords,
    )..where((table) => table.id.equals(id))).write(
      MealRecordsCompanion(
        foodId: Value(foodId),
        foodName: Value(foodName.trim()),
        mealType: Value(mealType),
        amount: Value(amount),
        unit: Value(unit.trim()),
        caloriesPer100: Value(caloriesPer100),
        proteinPer100: Value(proteinPer100),
        totalCalories: Value(totalCalories),
        totalProtein: Value(totalProtein),
        recordDate: Value(recordDate),
        note: Value(_nullIfBlank(note)),
        updatedAt: Value(now),
      ),
    );
  }

  Future<int> deleteMealRecord(int id) {
    return (_database.delete(
      _database.mealRecords,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<List<DailyCalories>> getDailyCaloriesBetween(
    DateTime start,
    DateTime end,
  ) async {
    final startKey = formatRecordDate(start);
    final endKey = formatRecordDate(end);
    final total = _database.mealRecords.totalCalories.sum();

    final query = _database.selectOnly(_database.mealRecords)
      ..addColumns([_database.mealRecords.recordDate, total])
      ..where(
        _database.mealRecords.recordDate.isBetweenValues(startKey, endKey),
      )
      ..groupBy([_database.mealRecords.recordDate])
      ..orderBy([OrderingTerm.asc(_database.mealRecords.recordDate)]);

    final rows = await query.get();
    return rows.map((row) {
      return DailyCalories(
        date: row.read(_database.mealRecords.recordDate)!,
        totalCalories: row.read(total) ?? 0,
      );
    }).toList();
  }

  Stream<List<DailyCaloriesSummary>> watchRecentDailyCalories(int days) {
    final today = DateTime.now();
    final end = DateTime(today.year, today.month, today.day);
    final start = end.subtract(Duration(days: days - 1));

    return watchRecordsBetween(start, end).map((records) {
      final totalsByDate = <String, int>{};
      for (final record in records) {
        totalsByDate.update(
          record.recordDate,
          (value) => value + record.totalCalories,
          ifAbsent: () => record.totalCalories,
        );
      }

      return List.generate(days, (index) {
        final date = end.subtract(Duration(days: index));
        final key = formatRecordDate(date);
        return DailyCaloriesSummary(
          date: date,
          totalCalories: totalsByDate[key] ?? 0,
        );
      });
    });
  }

  SimpleSelectStatement<$MealRecordsTable, MealRecord> _recordsByDateQuery(
    String date,
  ) {
    return _database.select(_database.mealRecords)
      ..where((table) => table.recordDate.equals(date))
      ..orderBy([(table) => OrderingTerm.asc(table.createdAt)]);
  }

  int _sumCalories(List<MealRecord> records) {
    return records.fold<int>(
      0,
      (total, record) => total + record.totalCalories,
    );
  }

  double _sumProtein(List<MealRecord> records) {
    return records.fold<double>(
      0,
      (total, record) => total + (record.totalProtein ?? 0),
    );
  }

  static String formatRecordDate(DateTime date) {
    return record_date_formatter.formatRecordDate(date);
  }

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
