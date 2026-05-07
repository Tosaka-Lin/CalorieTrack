import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/models/meal_type.dart';
import '../../diary/providers/meal_record_repository_provider.dart';
import '../../diary/repositories/meal_record_repository.dart';
import '../../diary/utils/calorie_math.dart';

class QuickAddFoodScreen extends ConsumerStatefulWidget {
  const QuickAddFoodScreen({required this.food, super.key});

  final Food food;

  @override
  ConsumerState<QuickAddFoodScreen> createState() => _QuickAddFoodScreenState();
}

class _QuickAddFoodScreenState extends ConsumerState<QuickAddFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late MealType _mealType;
  late DateTime _recordDate;
  bool _isSaving = false;

  double? get _amount => _parseNumber(_amountController.text);

  int get _totalCalories {
    final amount = _amount;
    if (amount == null || amount <= 0) {
      return 0;
    }
    return (amount * widget.food.caloriesPer100 / 100).round();
  }

  double? get _totalProtein {
    final amount = _amount;
    final proteinPer100 = widget.food.protein;
    if (amount == null || amount <= 0 || proteinPer100 == null) {
      return null;
    }
    return calculateTotalProtein(amount: amount, proteinPer100: proteinPer100);
  }

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: _formatInitialNumber(widget.food.defaultAmount),
    );
    _mealType = MealType.breakfast;
    _recordDate = DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('快速记录')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.food.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (widget.food.brand != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.food.brand!,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        '每 100${widget.food.unit} ${_formatNumber(widget.food.caloriesPer100)} kcal',
                      ),
                      if (widget.food.protein != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '每 100${widget.food.unit} 蛋白质 ${_formatNumber(widget.food.protein!)}g',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '餐别',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              SegmentedButton<MealType>(
                segments: MealType.values.map((type) {
                  return ButtonSegment<MealType>(
                    value: type,
                    label: Text(type.label),
                  );
                }).toList(),
                selected: {_mealType},
                onSelectionChanged: (selection) {
                  setState(() => _mealType = selection.first);
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _amountController,
                        decoration: InputDecoration(
                          labelText: '数量',
                          suffixText: widget.food.unit,
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [_decimalInputFormatter],
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          final amount = _parseNumber(value);
                          if (amount == null || amount <= 0) {
                            return '数量必须大于 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event_outlined),
                        title: const Text('日期'),
                        subtitle: Text(
                          MealRecordRepository.formatRecordDate(_recordDate),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _pickDate,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '本次热量',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        _recordSummaryText(_totalCalories, _totalProtein),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(_isSaving ? '保存中...' : '保存记录'),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _recordDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selected != null) {
      setState(() => _recordDate = selected);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref
          .read(mealRecordRepositoryProvider)
          .insertMealRecord(
            foodId: widget.food.id,
            foodName: widget.food.name,
            mealType: _mealType.value,
            amount: _amount!,
            unit: widget.food.unit,
            caloriesPer100: widget.food.caloriesPer100,
            proteinPer100: widget.food.protein,
            totalCalories: _totalCalories,
            totalProtein: _totalProtein,
            recordDate: MealRecordRepository.formatRecordDate(_recordDate),
          );

      if (!mounted) {
        return;
      }
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('饮食记录已保存')));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('保存失败：$error')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}

double? _parseNumber(String? value) {
  final normalized = value?.trim().replaceAll(',', '.') ?? '';
  if (normalized.isEmpty) {
    return null;
  }
  return double.tryParse(normalized);
}

String _formatInitialNumber(double? value) {
  if (value == null) {
    return '';
  }
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value.toString();
}

String _formatNumber(double value) {
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value.toStringAsFixed(1);
}

String _recordSummaryText(int calories, double? protein) {
  if (protein == null) {
    return '$calories kcal';
  }
  return '$calories kcal · 蛋白质 ${_formatNumber(protein)}g';
}

final _decimalInputFormatter = FilteringTextInputFormatter.allow(
  RegExp(r'^\d*[\.,]?\d{0,2}'),
);
