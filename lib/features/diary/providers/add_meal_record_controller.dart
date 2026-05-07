import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/meal_type.dart';
import '../repositories/meal_record_repository.dart';
import 'meal_record_repository_provider.dart';

class AddMealRecordState {
  const AddMealRecordState({
    required this.mealType,
    required this.recordDate,
    this.foodName = '',
    this.amountText = '',
    this.unit = 'g',
    this.caloriesPer100Text = '',
    this.totalCaloriesText = '',
    this.note = '',
    this.isTotalCaloriesManual = false,
    this.isSaving = false,
  });

  factory AddMealRecordState.initial() {
    return AddMealRecordState(
      mealType: MealType.breakfast,
      recordDate: DateTime.now(),
    );
  }

  final MealType mealType;
  final DateTime recordDate;
  final String foodName;
  final String amountText;
  final String unit;
  final String caloriesPer100Text;
  final String totalCaloriesText;
  final String note;
  final bool isTotalCaloriesManual;
  final bool isSaving;

  double? get amount => _parseNumber(amountText);

  double? get caloriesPer100 => _parseNumber(caloriesPer100Text);

  int? get totalCalories {
    final value = _parseNumber(totalCaloriesText);
    if (value == null) {
      return null;
    }
    return value.round();
  }

  String get recordDateKey {
    return MealRecordRepository.formatRecordDate(recordDate);
  }

  AddMealRecordState copyWith({
    MealType? mealType,
    DateTime? recordDate,
    String? foodName,
    String? amountText,
    String? unit,
    String? caloriesPer100Text,
    String? totalCaloriesText,
    String? note,
    bool? isTotalCaloriesManual,
    bool? isSaving,
  }) {
    return AddMealRecordState(
      mealType: mealType ?? this.mealType,
      recordDate: recordDate ?? this.recordDate,
      foodName: foodName ?? this.foodName,
      amountText: amountText ?? this.amountText,
      unit: unit ?? this.unit,
      caloriesPer100Text: caloriesPer100Text ?? this.caloriesPer100Text,
      totalCaloriesText: totalCaloriesText ?? this.totalCaloriesText,
      note: note ?? this.note,
      isTotalCaloriesManual:
          isTotalCaloriesManual ?? this.isTotalCaloriesManual,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  static double? _parseNumber(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }
}

class AddMealRecordController extends Notifier<AddMealRecordState> {
  @override
  AddMealRecordState build() {
    return AddMealRecordState.initial();
  }

  void updateMealType(MealType mealType) {
    state = state.copyWith(mealType: mealType);
  }

  void updateFoodName(String value) {
    state = state.copyWith(foodName: value);
  }

  void updateAmount(String value) {
    state = _withAutoCalculatedTotal(state.copyWith(amountText: value));
  }

  void updateUnit(String value) {
    state = state.copyWith(unit: value);
  }

  void updateCaloriesPer100(String value) {
    state = _withAutoCalculatedTotal(state.copyWith(caloriesPer100Text: value));
  }

  void updateTotalCalories(String value) {
    state = state.copyWith(
      totalCaloriesText: value,
      isTotalCaloriesManual: value.trim().isNotEmpty,
    );
  }

  void updateNote(String value) {
    state = state.copyWith(note: value);
  }

  void updateRecordDate(DateTime value) {
    state = state.copyWith(recordDate: value);
  }

  String? validate() {
    if (state.foodName.trim().isEmpty) {
      return '请输入食物名称';
    }

    final amount = state.amount;
    if (state.amountText.trim().isNotEmpty && (amount == null || amount <= 0)) {
      return '数量必须大于 0';
    }

    final caloriesPer100 = state.caloriesPer100;
    if (state.caloriesPer100Text.trim().isNotEmpty &&
        (caloriesPer100 == null || caloriesPer100 <= 0)) {
      return '每 100g/ml 热量必须大于 0';
    }

    final totalCalories = state.totalCalories;
    if (totalCalories == null || totalCalories <= 0) {
      return '总热量必须大于 0';
    }

    if (state.recordDateKey.isEmpty) {
      return '请选择日期';
    }

    return null;
  }

  Future<String?> save() async {
    final error = validate();
    if (error != null) {
      return error;
    }

    state = state.copyWith(isSaving: true);
    try {
      await ref
          .read(mealRecordRepositoryProvider)
          .insertMealRecord(
            foodName: state.foodName,
            mealType: state.mealType.value,
            amount: state.amount ?? 0,
            unit: state.unit,
            caloriesPer100: state.caloriesPer100 ?? 0,
            totalCalories: state.totalCalories!,
            totalProtein: null,
            recordDate: state.recordDateKey,
            note: state.note,
          );
      return null;
    } finally {
      state = state.copyWith(isSaving: false);
    }
  }

  AddMealRecordState _withAutoCalculatedTotal(AddMealRecordState next) {
    if (next.isTotalCaloriesManual) {
      return next;
    }

    final amount = next.amount;
    final caloriesPer100 = next.caloriesPer100;
    if (amount == null ||
        amount <= 0 ||
        caloriesPer100 == null ||
        caloriesPer100 <= 0) {
      return next.copyWith(totalCaloriesText: '');
    }

    final total = (amount * caloriesPer100 / 100).round();
    return next.copyWith(totalCaloriesText: total.toString());
  }
}

final addMealRecordControllerProvider =
    NotifierProvider.autoDispose<AddMealRecordController, AddMealRecordState>(
      AddMealRecordController.new,
    );
