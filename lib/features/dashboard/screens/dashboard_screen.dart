import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/models/meal_type.dart';
import '../../diary/providers/meal_record_repository_provider.dart';
import '../../diary/repositories/meal_record_repository.dart';
import '../../diary/screens/add_meal_record_screen.dart';
import '../../diary/screens/edit_meal_record_screen.dart';
import '../../settings/providers/settings_repository_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final dateKey = MealRecordRepository.formatRecordDate(now);
    final recordsAsync = ref.watch(mealRecordsByDateProvider(dateKey));
    final totalCaloriesAsync = ref.watch(totalCaloriesByDateProvider(dateKey));
    final totalProteinAsync = ref.watch(totalProteinByDateProvider(dateKey));
    final settingsAsync = ref.watch(userSettingsProvider);
    final totalCalories = totalCaloriesAsync.value ?? 0;
    final totalProtein = totalProteinAsync.value ?? 0;
    final dailyGoal = settingsAsync.value?.dailyCalorieGoal ?? 1800;
    final remainingCalories = dailyGoal - totalCalories;
    final progress = dailyGoal <= 0
        ? 0.0
        : (totalCalories / dailyGoal).clamp(0.0, 1.0);
    final weekdays = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'];
    final today = '${now.month}月${now.day}日 ${weekdays[now.weekday - 1]}';
    final colorScheme = Theme.of(context).colorScheme;
    final records = recordsAsync.value ?? const <MealRecord>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('今日'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: '选择日期',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddMealRecord(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('记录饮食'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            Text(
              today,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '今日已摄入',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          totalCalories.toString(),
                          style: Theme.of(context).textTheme.displaySmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colorScheme.primary,
                              ),
                        ),
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Text(
                            'kcal',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        backgroundColor: colorScheme.primaryContainer,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _Metric(
                            label: '每日目标',
                            value: '$dailyGoal kcal',
                          ),
                        ),
                        Expanded(
                          child: _Metric(
                            label: '剩余',
                            value: '$remainingCalories kcal',
                          ),
                        ),
                        Expanded(
                          child: _Metric(
                            label: '蛋白质',
                            value: '${_formatProtein(totalProtein)} g',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            for (final mealType in MealType.values) ...[
              _MealCard(
                mealType: mealType,
                records: records
                    .where((record) => record.mealType == mealType.value)
                    .toList(),
                onAdd: () => _openAddMealRecord(context, mealType),
                onEdit: (record) => _openEditMealRecord(context, record),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  void _openAddMealRecord(BuildContext context, [MealType? defaultMealType]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddMealRecordScreen(defaultMealType: defaultMealType),
      ),
    );
  }

  void _openEditMealRecord(BuildContext context, MealRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditMealRecordScreen(record: record),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({
    required this.mealType,
    required this.records,
    required this.onAdd,
    required this.onEdit,
  });

  final MealType mealType;
  final List<MealRecord> records;
  final VoidCallback onAdd;
  final ValueChanged<MealRecord> onEdit;

  @override
  Widget build(BuildContext context) {
    final total = records.fold<int>(
      0,
      (sum, record) => sum + record.totalCalories,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              title: Text(
                mealType.label,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                records.isEmpty ? '还没有${mealType.label}记录' : '$total kcal',
              ),
              trailing: IconButton(
                onPressed: onAdd,
                icon: const Icon(Icons.add_circle_outline_rounded),
                tooltip: '添加${mealType.label}',
              ),
            ),
            if (records.isNotEmpty)
              for (final record in records.take(3))
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(record.foodName),
                  subtitle: Text(
                    '${_formatNumber(record.amount)} ${record.unit}',
                  ),
                  trailing: Text(_recordNutritionText(record)),
                  onTap: () => onEdit(record),
                ),
          ],
        ),
      ),
    );
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }
}

String _recordNutritionText(MealRecord record) {
  final protein = record.totalProtein;
  if (protein == null) {
    return '${record.totalCalories} kcal';
  }
  return '${record.totalCalories} kcal · 蛋白质 ${_formatProtein(protein)}g';
}

String _formatProtein(double value) {
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value.toStringAsFixed(1);
}
