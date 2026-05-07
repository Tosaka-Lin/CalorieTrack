import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../diary/models/daily_calories_summary.dart';

class CalorieLineChart extends StatelessWidget {
  const CalorieLineChart({
    required this.items,
    required this.dailyGoal,
    super.key,
  });

  final List<DailyCaloriesSummary> items;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final maxCalories = items.fold<int>(
      dailyGoal,
      (max, item) => item.totalCalories > max ? item.totalCalories : max,
    );
    final maxY = _niceMaxY(maxCalories);
    final spots = List.generate(items.length, (index) {
      return FlSpot(index.toDouble(), items[index].totalCalories.toDouble());
    });

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (items.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) {
              return spots.map((spot) {
                final item = items[spot.x.toInt()];
                return LineTooltipItem(
                  '${_formatDate(item.date)}\n${item.totalCalories} kcal',
                  TextStyle(
                    color: colorScheme.onInverseSurface,
                    fontWeight: FontWeight.w700,
                  ),
                );
              }).toList();
            },
          ),
        ),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: colorScheme.outlineVariant, strokeWidth: 1);
          },
        ),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: dailyGoal.toDouble(),
              color: colorScheme.error,
              strokeWidth: 1.5,
              dashArray: [8, 6],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                padding: const EdgeInsets.only(right: 4, bottom: 4),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
                labelResolver: (_) => '目标 $dailyGoal',
              ),
            ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, meta) {
                if (value == 0 || value == maxY || value == dailyGoal) {
                  return const SizedBox.shrink();
                }
                return Text(
                  value.round().toString(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: _bottomInterval(items.length),
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= items.length || value != index) {
                  return const SizedBox.shrink();
                }
                final date = items[index].date;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${date.month}/${date.day}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            barWidth: 3,
            color: colorScheme.primary,
            belowBarData: BarAreaData(
              show: true,
              color: colorScheme.primary.withValues(alpha: 0.12),
            ),
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 3,
                  color: colorScheme.primary,
                  strokeWidth: 2,
                  strokeColor: colorScheme.surface,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  double _niceMaxY(int maxCalories) {
    final padded = (maxCalories * 1.18).ceil();
    if (padded <= 1000) {
      return 1000;
    }
    return ((padded / 500).ceil() * 500).toDouble();
  }

  double _bottomInterval(int length) {
    if (length <= 7) {
      return 1;
    }
    return 5;
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$month/$day';
  }
}
