int calculateTotalCalories({
  required double amount,
  required double caloriesPer100,
}) {
  return (amount * caloriesPer100 / 100).round();
}

double calculateTotalProtein({
  required double amount,
  required double proteinPer100,
}) {
  return amount * proteinPer100 / 100;
}

int calculateRemainingCalories({
  required int dailyGoal,
  required int consumedCalories,
}) {
  return dailyGoal - consumedCalories;
}
