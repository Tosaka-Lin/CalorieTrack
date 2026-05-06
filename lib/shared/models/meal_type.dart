enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  String get value {
    return switch (this) {
      MealType.breakfast => 'breakfast',
      MealType.lunch => 'lunch',
      MealType.dinner => 'dinner',
      MealType.snack => 'snack',
    };
  }

  String get label {
    return switch (this) {
      MealType.breakfast => '早餐',
      MealType.lunch => '午餐',
      MealType.dinner => '晚餐',
      MealType.snack => '加餐',
    };
  }

  static MealType fromValue(String value) {
    return MealType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => MealType.breakfast,
    );
  }
}
