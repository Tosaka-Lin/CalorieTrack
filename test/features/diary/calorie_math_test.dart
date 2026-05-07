import 'package:calorie_track/features/diary/utils/calorie_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calorie math', () {
    test('calculates total calories from amount and calories per 100', () {
      expect(calculateTotalCalories(amount: 150, caloriesPer100: 116), 174);
      expect(calculateTotalCalories(amount: 37.5, caloriesPer100: 143), 54);
    });

    test('calculates total protein from amount and protein per 100', () {
      expect(calculateTotalProtein(amount: 150, proteinPer100: 12), 18);
      expect(calculateTotalProtein(amount: 37.5, proteinPer100: 8), 3);
    });

    test('calculates remaining daily calories', () {
      expect(
        calculateRemainingCalories(dailyGoal: 1800, consumedCalories: 650),
        1150,
      );
      expect(
        calculateRemainingCalories(dailyGoal: 1800, consumedCalories: 1900),
        -100,
      );
    });
  });
}
