import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';

class FoodListTile extends StatelessWidget {
  const FoodListTile({
    required this.food,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Food food;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final nutritionText = _nutritionText(food);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (food.brand != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        food.brand!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '每 100${food.unit} ${_formatNumber(food.caloriesPer100)} kcal',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (nutritionText != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        nutritionText,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<_FoodAction>(
                tooltip: '食物操作',
                onSelected: (action) {
                  switch (action) {
                    case _FoodAction.edit:
                      onEdit();
                    case _FoodAction.delete:
                      onDelete();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: _FoodAction.edit, child: Text('编辑')),
                  PopupMenuItem(value: _FoodAction.delete, child: Text('删除')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String? _nutritionText(Food food) {
    final parts = <String>[];
    if (food.protein != null) {
      parts.add('蛋白质 ${_formatNumber(food.protein!)}g');
    }
    if (food.carbs != null) {
      parts.add('碳水 ${_formatNumber(food.carbs!)}g');
    }
    if (food.fat != null) {
      parts.add('脂肪 ${_formatNumber(food.fat!)}g');
    }
    if (parts.isEmpty) {
      return null;
    }
    return parts.join(' · ');
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }
}

enum _FoodAction { edit, delete }
