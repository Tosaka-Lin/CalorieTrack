import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';

class ReminderSettingsDraft {
  const ReminderSettingsDraft({
    required this.breakfastEnabled,
    required this.breakfastTime,
    required this.lunchEnabled,
    required this.lunchTime,
    required this.dinnerEnabled,
    required this.dinnerTime,
    required this.summaryEnabled,
    required this.summaryTime,
  });

  factory ReminderSettingsDraft.fromSettings(UserSetting settings) {
    return ReminderSettingsDraft(
      breakfastEnabled: settings.breakfastReminderEnabled,
      breakfastTime: settings.breakfastReminderTime,
      lunchEnabled: settings.lunchReminderEnabled,
      lunchTime: settings.lunchReminderTime,
      dinnerEnabled: settings.dinnerReminderEnabled,
      dinnerTime: settings.dinnerReminderTime,
      summaryEnabled: settings.summaryReminderEnabled,
      summaryTime: settings.summaryReminderTime,
    );
  }

  final bool breakfastEnabled;
  final String breakfastTime;
  final bool lunchEnabled;
  final String lunchTime;
  final bool dinnerEnabled;
  final String dinnerTime;
  final bool summaryEnabled;
  final String summaryTime;

  ReminderSettingsDraft copyWith({
    bool? breakfastEnabled,
    String? breakfastTime,
    bool? lunchEnabled,
    String? lunchTime,
    bool? dinnerEnabled,
    String? dinnerTime,
    bool? summaryEnabled,
    String? summaryTime,
  }) {
    return ReminderSettingsDraft(
      breakfastEnabled: breakfastEnabled ?? this.breakfastEnabled,
      breakfastTime: breakfastTime ?? this.breakfastTime,
      lunchEnabled: lunchEnabled ?? this.lunchEnabled,
      lunchTime: lunchTime ?? this.lunchTime,
      dinnerEnabled: dinnerEnabled ?? this.dinnerEnabled,
      dinnerTime: dinnerTime ?? this.dinnerTime,
      summaryEnabled: summaryEnabled ?? this.summaryEnabled,
      summaryTime: summaryTime ?? this.summaryTime,
    );
  }
}

class ReminderSettingsSection extends StatelessWidget {
  const ReminderSettingsSection({
    required this.settings,
    required this.onChanged,
    super.key,
  });

  final UserSetting settings;
  final ValueChanged<ReminderSettingsDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final draft = ReminderSettingsDraft.fromSettings(settings);

    return Card(
      child: Column(
        children: [
          _ReminderTile(
            title: '早餐提醒',
            enabled: draft.breakfastEnabled,
            timeText: draft.breakfastTime,
            onToggle: (value) =>
                onChanged(draft.copyWith(breakfastEnabled: value)),
            onPickTime: () async {
              final time = await _pickTime(context, draft.breakfastTime);
              if (time != null) {
                onChanged(draft.copyWith(breakfastTime: time));
              }
            },
          ),
          const Divider(height: 1),
          _ReminderTile(
            title: '午餐提醒',
            enabled: draft.lunchEnabled,
            timeText: draft.lunchTime,
            onToggle: (value) => onChanged(draft.copyWith(lunchEnabled: value)),
            onPickTime: () async {
              final time = await _pickTime(context, draft.lunchTime);
              if (time != null) {
                onChanged(draft.copyWith(lunchTime: time));
              }
            },
          ),
          const Divider(height: 1),
          _ReminderTile(
            title: '晚餐提醒',
            enabled: draft.dinnerEnabled,
            timeText: draft.dinnerTime,
            onToggle: (value) =>
                onChanged(draft.copyWith(dinnerEnabled: value)),
            onPickTime: () async {
              final time = await _pickTime(context, draft.dinnerTime);
              if (time != null) {
                onChanged(draft.copyWith(dinnerTime: time));
              }
            },
          ),
          const Divider(height: 1),
          _ReminderTile(
            title: '晚间总结提醒',
            enabled: draft.summaryEnabled,
            timeText: draft.summaryTime,
            onToggle: (value) =>
                onChanged(draft.copyWith(summaryEnabled: value)),
            onPickTime: () async {
              final time = await _pickTime(context, draft.summaryTime);
              if (time != null) {
                onChanged(draft.copyWith(summaryTime: time));
              }
            },
          ),
        ],
      ),
    );
  }

  Future<String?> _pickTime(BuildContext context, String timeText) async {
    final initial = _parseTime(timeText);
    final selected = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (selected == null) {
      return null;
    }
    final hour = selected.hour.toString().padLeft(2, '0');
    final minute = selected.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  TimeOfDay _parseTime(String value) {
    final parts = value.split(':');
    if (parts.length != 2) {
      return const TimeOfDay(hour: 8, minute: 30);
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return const TimeOfDay(hour: 8, minute: 30);
    }
    return TimeOfDay(hour: hour, minute: minute);
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.title,
    required this.enabled,
    required this.timeText,
    required this.onToggle,
    required this.onPickTime,
  });

  final String title;
  final bool enabled;
  final String timeText;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.notifications_none_rounded),
      title: Text(title),
      subtitle: Text(timeText),
      onTap: onPickTime,
      trailing: Switch(value: enabled, onChanged: onToggle),
    );
  }
}
