import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../providers/food_repository_provider.dart';

class FoodFormScreen extends ConsumerStatefulWidget {
  const FoodFormScreen({this.food, super.key});

  final Food? food;

  @override
  ConsumerState<FoodFormScreen> createState() => _FoodFormScreenState();
}

class _FoodFormScreenState extends ConsumerState<FoodFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _proteinController;
  late final TextEditingController _carbsController;
  late final TextEditingController _fatController;
  late final TextEditingController _defaultAmountController;
  late String _unit;
  bool _isSaving = false;

  bool get _isEditing => widget.food != null;

  @override
  void initState() {
    super.initState();
    final food = widget.food;
    _nameController = TextEditingController(text: food?.name ?? '');
    _brandController = TextEditingController(text: food?.brand ?? '');
    _caloriesController = TextEditingController(
      text: _formatInitialNumber(food?.caloriesPer100),
    );
    _proteinController = TextEditingController(
      text: _formatInitialNumber(food?.protein),
    );
    _carbsController = TextEditingController(
      text: _formatInitialNumber(food?.carbs),
    );
    _fatController = TextEditingController(
      text: _formatInitialNumber(food?.fat),
    );
    _defaultAmountController = TextEditingController(
      text: _formatInitialNumber(food?.defaultAmount),
    );
    _unit = food?.unit ?? 'g';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _defaultAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? '编辑食物' : '新增食物')),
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
                        '基础信息',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: '食物名称'),
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '食物名称不能为空';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _brandController,
                        decoration: const InputDecoration(
                          labelText: '品牌',
                          hintText: '可为空',
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _caloriesController,
                              decoration: const InputDecoration(
                                labelText: '每 100g/ml 热量',
                                suffixText: 'kcal',
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [_decimalInputFormatter],
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                final calories = _parseNumber(value);
                                if (calories == null || calories <= 0) {
                                  return '热量必须大于 0';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 104,
                            child: DropdownButtonFormField<String>(
                              initialValue: _unit,
                              decoration: const InputDecoration(
                                labelText: '单位',
                              ),
                              items: const [
                                DropdownMenuItem(value: 'g', child: Text('g')),
                                DropdownMenuItem(
                                  value: 'ml',
                                  child: Text('ml'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _unit = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _defaultAmountController,
                        decoration: const InputDecoration(
                          labelText: '默认数量',
                          hintText: '可为空',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [_decimalInputFormatter],
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            _validateOptionalNonNegative(value, '默认数量不能小于 0'),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '营养素',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 14),
                      _NutrientField(
                        controller: _proteinController,
                        label: '蛋白质',
                      ),
                      const SizedBox(height: 12),
                      _NutrientField(controller: _carbsController, label: '碳水'),
                      const SizedBox(height: 12),
                      _NutrientField(controller: _fatController, label: '脂肪'),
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
            label: Text(_isSaving ? '保存中...' : '保存食物'),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repository = ref.read(foodRepositoryProvider);
      final caloriesPer100 = _parseNumber(_caloriesController.text)!;
      final defaultAmount = _parseNumber(_defaultAmountController.text);

      if (_isEditing) {
        await repository.updateFood(
          id: widget.food!.id,
          name: _nameController.text,
          brand: _brandController.text,
          unit: _unit,
          caloriesPer100: caloriesPer100,
          protein: _parseNumber(_proteinController.text),
          carbs: _parseNumber(_carbsController.text),
          fat: _parseNumber(_fatController.text),
          defaultAmount: defaultAmount,
        );
      } else {
        await repository.insertFood(
          name: _nameController.text,
          brand: _brandController.text,
          unit: _unit,
          caloriesPer100: caloriesPer100,
          protein: _parseNumber(_proteinController.text),
          carbs: _parseNumber(_carbsController.text),
          fat: _parseNumber(_fatController.text),
          defaultAmount: defaultAmount,
        );
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_isEditing ? '食物已更新' : '食物已新增')));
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

class _NutrientField extends StatelessWidget {
  const _NutrientField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: '可为空',
        suffixText: 'g',
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [_decimalInputFormatter],
      textInputAction: TextInputAction.next,
      validator: (value) => _validateOptionalNonNegative(value, '$label不能小于 0'),
    );
  }
}

String? _validateOptionalNonNegative(String? value, String message) {
  final number = _parseNumber(value);
  if ((value == null || value.trim().isEmpty) || number == null) {
    return null;
  }
  if (number < 0) {
    return message;
  }
  return null;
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

final _decimalInputFormatter = FilteringTextInputFormatter.allow(
  RegExp(r'^\d*[\.,]?\d{0,2}'),
);
