import 'package:flutter/material.dart';

enum DayCaloriesStatus {
  underTarget,
  nearTarget,
  overTarget;

  String get label {
    return switch (this) {
      DayCaloriesStatus.underTarget => '未达标',
      DayCaloriesStatus.nearTarget => '接近目标',
      DayCaloriesStatus.overTarget => '已超标',
    };
  }
}

class DayStatusBadge extends StatelessWidget {
  const DayStatusBadge({
    required this.totalCalories,
    required this.dailyGoal,
    super.key,
  });

  final int totalCalories;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final status = resolveDayCaloriesStatus(totalCalories, dailyGoal);
    final colors = _colorsForStatus(context, status);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          status.label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: colors.foreground,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

DayCaloriesStatus resolveDayCaloriesStatus(int totalCalories, int dailyGoal) {
  if (dailyGoal <= 0 || totalCalories < dailyGoal * 0.8) {
    return DayCaloriesStatus.underTarget;
  }
  if (totalCalories <= dailyGoal) {
    return DayCaloriesStatus.nearTarget;
  }
  return DayCaloriesStatus.overTarget;
}

_BadgeColors _colorsForStatus(BuildContext context, DayCaloriesStatus status) {
  final colorScheme = Theme.of(context).colorScheme;
  return switch (status) {
    DayCaloriesStatus.underTarget => _BadgeColors(
      background: colorScheme.secondaryContainer,
      foreground: colorScheme.onSecondaryContainer,
    ),
    DayCaloriesStatus.nearTarget => _BadgeColors(
      background: colorScheme.primaryContainer,
      foreground: colorScheme.onPrimaryContainer,
    ),
    DayCaloriesStatus.overTarget => _BadgeColors(
      background: colorScheme.errorContainer,
      foreground: colorScheme.onErrorContainer,
    ),
  };
}

class _BadgeColors {
  const _BadgeColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}
