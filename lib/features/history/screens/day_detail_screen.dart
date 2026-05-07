import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/models/meal_type.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../diary/providers/meal_record_repository_provider.dart';
import '../../diary/screens/edit_meal_record_screen.dart';

class DayDetailScreen extends ConsumerWidget {
  const DayDetailScreen({required this.date, required this.dateKey, super.key});

  final DateTime date;
  final String dateKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(mealRecordsByDateProvider(dateKey));

    return Scaffold(
      appBar: AppBar(
        title: Text('${_formatDate(date)} ${_weekdayLabel(date)}'),
      ),
      body: SafeArea(
        child: recordsAsync.when(
          data: (records) {
            if (records.isEmpty) {
              return const EmptyState(
                icon: Icons.edit_calendar_rounded,
                title: '暂无记录',
                message: '这一天还没有饮食记录。',
              );
            }

            final totalCalories = records.fold<int>(
              0,
              (total, record) => total + record.totalCalories,
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        const Icon(Icons.local_fire_department_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '当日总摄入',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          '$totalCalories kcal',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                for (final mealType in MealType.values)
                  _MealSection(
                    mealType: mealType,
                    records: records
                        .where((record) => record.mealType == mealType.value)
                        .toList(),
                    onEdit: (record) => _openEdit(context, record),
                  ),
              ],
            );
          },
          loading: () => const LoadingView(),
          error: (error, stackTrace) =>
              ErrorState(title: '记录加载失败', message: error.toString()),
        ),
      ),
    );
  }

  void _openEdit(BuildContext context, MealRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditMealRecordScreen(record: record),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String _weekdayLabel(DateTime date) {
    const weekdays = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'];
    return weekdays[date.weekday - 1];
  }
}

class _MealSection extends StatelessWidget {
  const _MealSection({
    required this.mealType,
    required this.records,
    required this.onEdit,
  });

  final MealType mealType;
  final List<MealRecord> records;
  final ValueChanged<MealRecord> onEdit;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const SizedBox.shrink();
    }

    final sectionTotal = records.fold<int>(
      0,
      (total, record) => total + record.totalCalories,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    mealType.label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text('$sectionTotal kcal'),
              ],
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final record in records) ...[
                  _MealRecordTile(record: record, onTap: () => onEdit(record)),
                  if (record != records.last) const Divider(height: 1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MealRecordTile extends StatelessWidget {
  const _MealRecordTile({required this.record, required this.onTap});

  final MealRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(record.foodName),
      subtitle: Text('${_formatNumber(record.amount)} ${record.unit}'),
      trailing: Text(_recordNutritionText(record)),
      onTap: onTap,
    );
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  static String _recordNutritionText(MealRecord record) {
    final protein = record.totalProtein;
    if (protein == null) {
      return '${record.totalCalories} kcal';
    }
    return '${record.totalCalories} kcal · 蛋白质 ${_formatNumber(protein)}g';
  }
}
