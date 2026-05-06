import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/meal_type.dart';
import '../providers/add_meal_record_controller.dart';

class AddMealRecordScreen extends ConsumerStatefulWidget {
  const AddMealRecordScreen({super.key});

  @override
  ConsumerState<AddMealRecordScreen> createState() =>
      _AddMealRecordScreenState();
}

class _AddMealRecordScreenState extends ConsumerState<AddMealRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _foodNameController;
  late final TextEditingController _amountController;
  late final TextEditingController _caloriesPer100Controller;
  late final TextEditingController _totalCaloriesController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final state = ref.read(addMealRecordControllerProvider);
    _foodNameController = TextEditingController(text: state.foodName);
    _amountController = TextEditingController(text: state.amountText);
    _caloriesPer100Controller = TextEditingController(
      text: state.caloriesPer100Text,
    );
    _totalCaloriesController = TextEditingController(
      text: state.totalCaloriesText,
    );
    _noteController = TextEditingController(text: state.note);
  }

  @override
  void dispose() {
    _foodNameController.dispose();
    _amountController.dispose();
    _caloriesPer100Controller.dispose();
    _totalCaloriesController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addMealRecordControllerProvider);
    final controller = ref.read(addMealRecordControllerProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    _syncTotalCaloriesController(state.totalCaloriesText);

    return Scaffold(
      appBar: AppBar(title: const Text('添加饮食')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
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
                selected: {state.mealType},
                onSelectionChanged: (selection) {
                  controller.updateMealType(selection.first);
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
                        '食物信息',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _foodNameController,
                        decoration: const InputDecoration(
                          labelText: '食物名称',
                          hintText: '例如：米饭',
                        ),
                        textInputAction: TextInputAction.next,
                        onChanged: controller.updateFoodName,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '请输入食物名称';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _amountController,
                              decoration: const InputDecoration(
                                labelText: '数量',
                                hintText: '100',
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [_decimalInputFormatter],
                              textInputAction: TextInputAction.next,
                              onChanged: controller.updateAmount,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return null;
                                }
                                final amount = double.tryParse(
                                  value.trim().replaceAll(',', '.'),
                                );
                                if (amount == null || amount <= 0) {
                                  return '数量必须大于 0';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 104,
                            child: DropdownButtonFormField<String>(
                              initialValue: state.unit,
                              decoration: const InputDecoration(
                                labelText: '单位',
                              ),
                              items: const [
                                DropdownMenuItem(value: 'g', child: Text('g')),
                                DropdownMenuItem(
                                  value: 'ml',
                                  child: Text('ml'),
                                ),
                                DropdownMenuItem(value: '份', child: Text('份')),
                                DropdownMenuItem(value: '个', child: Text('个')),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  controller.updateUnit(value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _caloriesPer100Controller,
                        decoration: const InputDecoration(
                          labelText: '每 100g/ml 热量',
                          suffixText: 'kcal',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [_decimalInputFormatter],
                        textInputAction: TextInputAction.next,
                        onChanged: controller.updateCaloriesPer100,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return null;
                          }
                          final calories = double.tryParse(
                            value.trim().replaceAll(',', '.'),
                          );
                          if (calories == null || calories <= 0) {
                            return '每 100g/ml 热量必须大于 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _totalCaloriesController,
                        decoration: const InputDecoration(
                          labelText: '总热量',
                          suffixText: 'kcal',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.next,
                        onChanged: controller.updateTotalCalories,
                        validator: (value) {
                          final total = int.tryParse(value?.trim() ?? '');
                          if (total == null || total <= 0) {
                            return '总热量必须大于 0';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event_outlined),
                        title: const Text('日期'),
                        subtitle: Text(state.recordDateKey),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _pickDate(context),
                      ),
                      const Divider(height: 24),
                      TextFormField(
                        controller: _noteController,
                        decoration: const InputDecoration(
                          labelText: '备注',
                          hintText: '可选',
                        ),
                        minLines: 2,
                        maxLines: 4,
                        textInputAction: TextInputAction.newline,
                        onChanged: controller.updateNote,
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
                        '${state.totalCalories ?? 0} kcal',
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
            onPressed: state.isSaving ? null : _save,
            icon: state.isSaving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(state.isSaving ? '保存中...' : '保存记录'),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final state = ref.read(addMealRecordControllerProvider);
    final selected = await showDatePicker(
      context: context,
      initialDate: state.recordDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selected != null) {
      ref
          .read(addMealRecordControllerProvider.notifier)
          .updateRecordDate(selected);
    }
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    final controller = ref.read(addMealRecordControllerProvider.notifier);
    final stateError = controller.validate();
    if (!formValid || stateError != null) {
      _showSnackBar(stateError ?? '请检查表单内容');
      return;
    }

    final error = await controller.save();
    if (!mounted) {
      return;
    }

    if (error != null) {
      _showSnackBar(error);
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('饮食记录已保存')));
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _syncTotalCaloriesController(String value) {
    if (_totalCaloriesController.text == value) {
      return;
    }

    _totalCaloriesController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }
}

final _decimalInputFormatter = FilteringTextInputFormatter.allow(
  RegExp(r'^\d*[\.,]?\d{0,2}'),
);
