import 'package:flutter/material.dart';

import '../../../shared/models/meal_type.dart';
import 'meal_record_form_screen.dart';

class AddMealRecordScreen extends StatelessWidget {
  const AddMealRecordScreen({this.defaultMealType, super.key});

  final MealType? defaultMealType;

  @override
  Widget build(BuildContext context) {
    return MealRecordFormScreen.add(defaultMealType: defaultMealType);
  }
}
