import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_view.dart';
import '../providers/reports_provider.dart';
import '../widgets/calorie_line_chart.dart';
import '../widgets/range_selector.dart';
import '../widgets/report_summary_card.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(reportStatsProvider);
    final range = ref.watch(reportRangeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('统计')),
      body: SafeArea(
        child: statsAsync.when(
          data: (stats) {
            if (!stats.hasAnyRecord) {
              return const EmptyState(
                icon: Icons.show_chart_rounded,
                title: '暂无统计',
                message: '开始记录饮食后，这里会显示摄入趋势和目标完成情况。',
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                RangeSelector(
                  selectedRange: range,
                  onChanged: (value) {
                    ref.read(reportRangeProvider.notifier).update(value);
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '最近 ${stats.range.days} 天每日摄入',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 260,
                          child: CalorieLineChart(
                            items: stats.chartItems,
                            dailyGoal: stats.dailyGoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.45,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    ReportSummaryCard(
                      label: '30 天平均',
                      value: '${stats.averageCalories}',
                      unit: 'kcal',
                      icon: Icons.monitor_heart_outlined,
                    ),
                    ReportSummaryCard(
                      label: '30 天最高',
                      value: '${stats.highestCalories}',
                      unit: 'kcal',
                      icon: Icons.trending_up_rounded,
                    ),
                    ReportSummaryCard(
                      label: '30 天最低',
                      value: '${stats.lowestCalories}',
                      unit: 'kcal',
                      icon: Icons.trending_down_rounded,
                    ),
                    ReportSummaryCard(
                      label: '达标天数',
                      value: '${stats.reachedDays}',
                      unit: '天',
                      icon: Icons.check_circle_outline_rounded,
                    ),
                    ReportSummaryCard(
                      label: '超标天数',
                      value: '${stats.overTargetDays}',
                      unit: '天',
                      icon: Icons.warning_amber_rounded,
                    ),
                    ReportSummaryCard(
                      label: '未达标天数',
                      value: '${stats.underTargetDays}',
                      unit: '天',
                      icon: Icons.flag_outlined,
                    ),
                  ],
                ),
              ],
            );
          },
          loading: () => const LoadingView(),
          error: (error, stackTrace) =>
              ErrorState(title: '统计加载失败', message: error.toString()),
        ),
      ),
    );
  }
}
