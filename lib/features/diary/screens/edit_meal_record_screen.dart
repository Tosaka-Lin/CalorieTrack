import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import 'meal_record_form_screen.dart';

class EditMealRecordScreen extends StatelessWidget {
  const EditMealRecordScreen({required this.record, super.key});

  final MealRecord record;

  @override
  Widget build(BuildContext context) {
    return MealRecordFormScreen.edit(record: record);
  }
}
