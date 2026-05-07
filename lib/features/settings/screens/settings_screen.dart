import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../food/repositories/food_repository.dart';
import '../providers/settings_repository_provider.dart';
import '../widgets/about_section.dart';
import '../widgets/calorie_goal_dialog.dart';
import '../widgets/reminder_settings_section.dart';
import '../widgets/reset_data_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(userSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: SafeArea(
        child: settingsAsync.when(
          data: (settings) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.local_fire_department_outlined),
                    title: const Text('每日目标'),
                    subtitle: Text('${settings.dailyCalorieGoal} kcal'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        _editDailyGoal(context, ref, settings.dailyCalorieGoal),
                  ),
                ),
                const SizedBox(height: 16),
                ReminderSettingsSection(
                  settings: settings,
                  onChanged: (draft) => _saveReminders(context, ref, draft),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: Text(
                      '重置全部数据',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    subtitle: const Text('清空饮食记录和食物库，并恢复默认设置'),
                    onTap: () => _resetData(context, ref),
                  ),
                ),
                const SizedBox(height: 16),
                const AboutSection(),
              ],
            );
          },
          loading: () => const LoadingView(),
          error: (error, stackTrace) =>
              ErrorState(title: '设置加载失败', message: error.toString()),
        ),
      ),
    );
  }

  Future<void> _editDailyGoal(
    BuildContext context,
    WidgetRef ref,
    int currentGoal,
  ) async {
    final goal = await showDialog<int>(
      context: context,
      builder: (_) => CalorieGoalDialog(initialGoal: currentGoal),
    );
    if (goal == null || !context.mounted) {
      return;
    }

    try {
      await ref.read(settingsRepositoryProvider).updateDailyCalorieGoal(goal);
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('每日目标已更新')));
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('保存失败：$error')));
    }
  }

  Future<void> _saveReminders(
    BuildContext context,
    WidgetRef ref,
    ReminderSettingsDraft draft,
  ) async {
    try {
      final repository = ref.read(settingsRepositoryProvider);
      await repository.updateReminderSettings(
        breakfastReminderEnabled: draft.breakfastEnabled,
        breakfastReminderTime: draft.breakfastTime,
        lunchReminderEnabled: draft.lunchEnabled,
        lunchReminderTime: draft.lunchTime,
        dinnerReminderEnabled: draft.dinnerEnabled,
        dinnerReminderTime: draft.dinnerTime,
        summaryReminderEnabled: draft.summaryEnabled,
        summaryReminderTime: draft.summaryTime,
      );
      final settings = await repository.getSettings();
      await ref.read(notificationServiceProvider).rescheduleReminders(settings);

      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('提醒设置已保存')));
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('提醒设置失败：$error')));
    }
  }

  Future<void> _resetData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const ResetDataDialog(),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      final settingsRepository = ref.read(settingsRepositoryProvider);
      await ref.read(notificationServiceProvider).cancelAllReminders();
      await settingsRepository.resetToDefaults();
      await FoodRepository(
        settingsRepository.database,
      ).seedDefaultFoodsIfNeeded();
      await ref
          .read(notificationServiceProvider)
          .rescheduleReminders(await settingsRepository.getSettings());

      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('全部数据已重置')));
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('重置失败：$error')));
    }
  }
}
