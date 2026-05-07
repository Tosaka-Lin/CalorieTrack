class MealRecordFormInput {
  const MealRecordFormInput({
    required this.foodName,
    required this.amount,
    required this.caloriesPer100,
    required this.totalCalories,
  });

  final String foodName;
  final double? amount;
  final double? caloriesPer100;
  final int? totalCalories;
}

String? validateMealRecordFormInput(MealRecordFormInput input) {
  if (input.foodName.trim().isEmpty) {
    return '请输入食物名称';
  }
  if (input.amount == null || input.amount! <= 0) {
    return '数量必须大于 0';
  }
  if (input.caloriesPer100 == null || input.caloriesPer100! <= 0) {
    return '每 100g/ml 热量必须大于 0';
  }
  if (input.totalCalories == null || input.totalCalories! <= 0) {
    return '总热量必须大于 0';
  }
  return null;
}
