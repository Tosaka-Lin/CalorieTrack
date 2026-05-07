import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../diary/providers/meal_record_repository_provider.dart';
import '../../settings/providers/settings_repository_provider.dart';
import '../models/report_stats.dart';

class ReportRangeController extends Notifier<ReportRange> {
  @override
  ReportRange build() {
    return ReportRange.sevenDays;
  }

  void update(ReportRange range) {
    state = range;
  }
}

final reportRangeProvider =
    NotifierProvider.autoDispose<ReportRangeController, ReportRange>(
      ReportRangeController.new,
    );

final reportStatsProvider = StreamProvider.autoDispose<ReportStats>((ref) {
  final range = ref.watch(reportRangeProvider);
  final dailyGoal =
      ref.watch(userSettingsProvider).value?.dailyCalorieGoal ?? 1800;
  final repository = ref.watch(mealRecordRepositoryProvider);

  return repository.watchRecentDailyCalories(30).map((thirtyDayItems) {
    return ReportStats(
      range: range,
      chartItems: thirtyDayItems.take(range.days).toList().reversed.toList(),
      thirtyDayItems: thirtyDayItems,
      dailyGoal: dailyGoal,
    );
  });
});
