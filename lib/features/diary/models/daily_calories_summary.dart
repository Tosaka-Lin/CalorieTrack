import '../utils/record_date_formatter.dart';

class DailyCaloriesSummary {
  const DailyCaloriesSummary({required this.date, required this.totalCalories});

  final DateTime date;
  final int totalCalories;

  String get dateKey => formatRecordDate(date);
}
