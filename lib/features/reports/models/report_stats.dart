import '../../diary/models/daily_calories_summary.dart';

enum ReportRange {
  sevenDays(7),
  thirtyDays(30);

  const ReportRange(this.days);

  final int days;

  String get label {
    return switch (this) {
      ReportRange.sevenDays => '7 天',
      ReportRange.thirtyDays => '30 天',
    };
  }
}

class ReportStats {
  const ReportStats({
    required this.range,
    required this.chartItems,
    required this.thirtyDayItems,
    required this.dailyGoal,
  });

  final ReportRange range;
  final List<DailyCaloriesSummary> chartItems;
  final List<DailyCaloriesSummary> thirtyDayItems;
  final int dailyGoal;

  bool get hasAnyRecord {
    return thirtyDayItems.any((item) => item.totalCalories > 0);
  }

  int get averageCalories {
    if (thirtyDayItems.isEmpty) {
      return 0;
    }
    final total = thirtyDayItems.fold<int>(
      0,
      (sum, item) => sum + item.totalCalories,
    );
    return (total / thirtyDayItems.length).round();
  }

  int get highestCalories {
    return thirtyDayItems.fold<int>(
      0,
      (highest, item) =>
          item.totalCalories > highest ? item.totalCalories : highest,
    );
  }

  int get lowestCalories {
    if (thirtyDayItems.isEmpty) {
      return 0;
    }
    return thirtyDayItems.fold<int>(
      thirtyDayItems.first.totalCalories,
      (lowest, item) =>
          item.totalCalories < lowest ? item.totalCalories : lowest,
    );
  }

  int get reachedDays {
    return thirtyDayItems.where((item) {
      return item.totalCalories >= dailyGoal * 0.8 &&
          item.totalCalories <= dailyGoal;
    }).length;
  }

  int get overTargetDays {
    return thirtyDayItems
        .where((item) => item.totalCalories > dailyGoal)
        .length;
  }

  int get underTargetDays {
    return thirtyDayItems.where((item) {
      return dailyGoal <= 0 || item.totalCalories < dailyGoal * 0.8;
    }).length;
  }
}
