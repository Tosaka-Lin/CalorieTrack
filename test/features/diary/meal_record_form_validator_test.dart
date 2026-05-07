import 'package:calorie_track/features/diary/utils/meal_record_form_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('meal record form validation', () {
    test('accepts valid input', () {
      final error = validateMealRecordFormInput(
        const MealRecordFormInput(
          foodName: '米饭',
          amount: 150,
          caloriesPer100: 116,
          totalCalories: 174,
        ),
      );

      expect(error, isNull);
    });

    test('rejects blank food name', () {
      final error = validateMealRecordFormInput(
        const MealRecordFormInput(
          foodName: '  ',
          amount: 150,
          caloriesPer100: 116,
          totalCalories: 174,
        ),
      );

      expect(error, '请输入食物名称');
    });

    test('rejects non-positive numeric fields', () {
      expect(
        validateMealRecordFormInput(
          const MealRecordFormInput(
            foodName: '米饭',
            amount: 0,
            caloriesPer100: 116,
            totalCalories: 174,
          ),
        ),
        '数量必须大于 0',
      );
      expect(
        validateMealRecordFormInput(
          const MealRecordFormInput(
            foodName: '米饭',
            amount: 150,
            caloriesPer100: 0,
            totalCalories: 174,
          ),
        ),
        '每 100g/ml 热量必须大于 0',
      );
      expect(
        validateMealRecordFormInput(
          const MealRecordFormInput(
            foodName: '米饭',
            amount: 150,
            caloriesPer100: 116,
            totalCalories: 0,
          ),
        ),
        '总热量必须大于 0',
      );
    });

    test('rejects negative protein fields', () {
      expect(
        validateMealRecordFormInput(
          const MealRecordFormInput(
            foodName: '米饭',
            amount: 150,
            caloriesPer100: 116,
            totalCalories: 174,
            proteinPer100: -1,
          ),
        ),
        'Protein cannot be less than 0',
      );
      expect(
        validateMealRecordFormInput(
          const MealRecordFormInput(
            foodName: '米饭',
            amount: 150,
            caloriesPer100: 116,
            totalCalories: 174,
            totalProtein: -1,
          ),
        ),
        'Protein cannot be less than 0',
      );
    });
  });
}
