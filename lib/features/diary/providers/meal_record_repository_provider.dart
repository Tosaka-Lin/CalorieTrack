import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/app_database.dart';
import '../models/daily_calories_summary.dart';
import '../repositories/meal_record_repository.dart';

final mealRecordRepositoryProvider = Provider<MealRecordRepository>((ref) {
  return MealRecordRepository(ref.watch(appDatabaseProvider));
});

final mealRecordsByDateProvider =
    StreamProvider.family<List<MealRecord>, String>((ref, date) {
      return ref.watch(mealRecordRepositoryProvider).watchRecordsByDate(date);
    });

final totalCaloriesByDateProvider = StreamProvider.family<int, String>((
  ref,
  date,
) {
  return ref.watch(mealRecordRepositoryProvider).watchTotalCaloriesByDate(date);
});

final totalProteinByDateProvider = StreamProvider.family<double, String>((
  ref,
  date,
) {
  return ref.watch(mealRecordRepositoryProvider).watchTotalProteinByDate(date);
});

final recentDailyCaloriesProvider =
    StreamProvider.autoDispose<List<DailyCaloriesSummary>>((ref) {
      return ref
          .watch(mealRecordRepositoryProvider)
          .watchRecentDailyCalories(30);
    });
