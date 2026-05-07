import 'package:calorie_track/features/diary/models/daily_calories_summary.dart';
import 'package:calorie_track/features/reports/models/report_stats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportStats', () {
    test('calculates 30-day summary values', () {
      final baseDate = DateTime(2026, 5, 7);
      final items = <DailyCaloriesSummary>[
        DailyCaloriesSummary(date: baseDate, totalCalories: 0),
        DailyCaloriesSummary(
          date: baseDate.subtract(const Duration(days: 1)),
          totalCalories: 1000,
        ),
        DailyCaloriesSummary(
          date: baseDate.subtract(const Duration(days: 2)),
          totalCalories: 1500,
        ),
        DailyCaloriesSummary(
          date: baseDate.subtract(const Duration(days: 3)),
          totalCalories: 1800,
        ),
        DailyCaloriesSummary(
          date: baseDate.subtract(const Duration(days: 4)),
          totalCalories: 2200,
        ),
      ];

      final stats = ReportStats(
        range: ReportRange.sevenDays,
        chartItems: items,
        thirtyDayItems: items,
        dailyGoal: 1800,
      );

      expect(stats.hasAnyRecord, isTrue);
      expect(stats.averageCalories, 1300);
      expect(stats.highestCalories, 2200);
      expect(stats.lowestCalories, 0);
      expect(stats.reachedDays, 2);
      expect(stats.overTargetDays, 1);
      expect(stats.underTargetDays, 2);
    });
  });
}
