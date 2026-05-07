int calculateTotalCalories({
  required double amount,
  required double caloriesPer100,
}) {
  return (amount * caloriesPer100 / 100).round();
}

int calculateRemainingCalories({
  required int dailyGoal,
  required int consumedCalories,
}) {
  return dailyGoal - consumedCalories;
}
