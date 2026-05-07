import 'package:calorie_track/core/database/app_database.dart';
import 'package:calorie_track/features/diary/repositories/meal_record_repository.dart';
import 'package:calorie_track/features/food/repositories/food_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late MealRecordRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = MealRecordRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  group('MealRecordRepository', () {
    test('inserts and queries records by date', () async {
      final foodId = await FoodRepository(database).insertFood(
        name: '米饭',
        unit: 'g',
        caloriesPer100: 116,
        protein: 2.6,
      );

      await repository.insertMealRecord(
        foodId: foodId,
        foodName: '米饭',
        mealType: 'lunch',
        amount: 150,
        unit: 'g',
        caloriesPer100: 116,
        proteinPer100: 2.6,
        totalCalories: 174,
        totalProtein: 3.9,
        recordDate: '2026-05-07',
      );

      final records = await repository.getRecordsByDate('2026-05-07');
      expect(records, hasLength(1));
      expect(records.single.foodName, '米饭');
      expect(records.single.foodId, foodId);
      expect(records.single.totalCalories, 174);
      expect(records.single.proteinPer100, 2.6);
      expect(records.single.totalProtein, 3.9);
    });

    test('sums total calories by date', () async {
      await repository.insertMealRecord(
        foodName: '米饭',
        mealType: 'lunch',
        amount: 150,
        unit: 'g',
        caloriesPer100: 116,
        totalCalories: 174,
        recordDate: '2026-05-07',
      );
      await repository.insertMealRecord(
        foodName: '鸡蛋',
        mealType: 'breakfast',
        amount: 50,
        unit: 'g',
        caloriesPer100: 143,
        totalCalories: 72,
        recordDate: '2026-05-07',
      );

      expect(await repository.getTotalCaloriesByDate('2026-05-07'), 246);
    });

    test('sums total protein by date', () async {
      await repository.insertMealRecord(
        foodName: '米饭',
        mealType: 'lunch',
        amount: 150,
        unit: 'g',
        caloriesPer100: 116,
        proteinPer100: 2.6,
        totalCalories: 174,
        totalProtein: 3.9,
        recordDate: '2026-05-07',
      );
      await repository.insertMealRecord(
        foodName: '鸡蛋',
        mealType: 'breakfast',
        amount: 50,
        unit: 'g',
        caloriesPer100: 143,
        proteinPer100: 12.6,
        totalCalories: 72,
        totalProtein: 6.3,
        recordDate: '2026-05-07',
      );
      await repository.insertMealRecord(
        foodName: '无蛋白质',
        mealType: 'snack',
        amount: 100,
        unit: 'g',
        caloriesPer100: 50,
        totalCalories: 50,
        recordDate: '2026-05-07',
      );

      expect(await repository.getTotalProteinByDate('2026-05-07'), 10.2);
    });

    test('updates and deletes records', () async {
      final id = await repository.insertMealRecord(
        foodName: '米饭',
        mealType: 'lunch',
        amount: 150,
        unit: 'g',
        caloriesPer100: 116,
        totalCalories: 174,
        recordDate: '2026-05-07',
      );

      await repository.updateMealRecord(
        id: id,
        foodName: '面条',
        mealType: 'dinner',
        amount: 200,
        unit: 'g',
        caloriesPer100: 137,
        proteinPer100: 4.5,
        totalCalories: 274,
        totalProtein: 9,
        recordDate: '2026-05-07',
      );

      var records = await repository.getRecordsByDate('2026-05-07');
      expect(records.single.foodName, '面条');
      expect(records.single.totalCalories, 274);
      expect(records.single.proteinPer100, 4.5);
      expect(records.single.totalProtein, 9);

      await repository.deleteMealRecord(id);
      records = await repository.getRecordsByDate('2026-05-07');
      expect(records, isEmpty);
    });
  });
}
