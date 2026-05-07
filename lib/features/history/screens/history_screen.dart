import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../diary/providers/meal_record_repository_provider.dart';
import '../../diary/repositories/meal_record_repository.dart';
import '../../settings/providers/settings_repository_provider.dart';
import '../widgets/day_calories_list_tile.dart';
import 'day_detail_screen.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyCaloriesAsync = ref.watch(recentDailyCaloriesProvider);
    final settingsAsync = ref.watch(userSettingsProvider);
    final dailyGoal = settingsAsync.value?.dailyCalorieGoal ?? 1800;

    return Scaffold(
      appBar: AppBar(title: const Text('记录')),
      body: SafeArea(
        child: dailyCaloriesAsync.when(
          data: (items) {
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemBuilder: (context, index) {
                final item = items[index];
                return DayCaloriesListTile(
                  date: item.date,
                  totalCalories: item.totalCalories,
                  dailyGoal: dailyGoal,
                  onTap: () => _openDayDetail(context, item.date),
                );
              },
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemCount: items.length,
            );
          },
          loading: () => const LoadingView(),
          error: (error, stackTrace) =>
              ErrorState(title: '记录加载失败', message: error.toString()),
        ),
      ),
    );
  }

  void _openDayDetail(BuildContext context, DateTime date) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DayDetailScreen(
          date: date,
          dateKey: MealRecordRepository.formatRecordDate(date),
        ),
      ),
    );
  }
}
