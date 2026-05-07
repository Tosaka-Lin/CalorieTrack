import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/models/meal_type.dart';
import '../../food/providers/food_repository_provider.dart';
import '../providers/meal_record_repository_provider.dart';
import '../repositories/meal_record_repository.dart';
import '../utils/calorie_math.dart';
import '../utils/meal_record_form_validator.dart';

enum MealRecordFormMode { add, edit }

class MealRecordFormScreen extends ConsumerStatefulWidget {
  const MealRecordFormScreen.add({this.defaultMealType, super.key})
    : record = null,
      mode = MealRecordFormMode.add;

  const MealRecordFormScreen.edit({required this.record, super.key})
    : defaultMealType = null,
      mode = MealRecordFormMode.edit;

  final MealRecordFormMode mode;
  final MealRecord? record;
  final MealType? defaultMealType;

  @override
  ConsumerState<MealRecordFormScreen> createState() =>
      _MealRecordFormScreenState();
}

class _MealRecordFormScreenState extends ConsumerState<MealRecordFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _foodNameController;
  late final TextEditingController _amountController;
  late final TextEditingController _caloriesPer100Controller;
  late final TextEditingController _proteinPer100Controller;
  late final TextEditingController _totalCaloriesController;
  late final TextEditingController _totalProteinController;
  late final TextEditingController _noteController;
  late MealType _mealType;
  late DateTime _recordDate;
  late String _unit;
  int? _selectedFoodId;
  List<Food> _foodSuggestions = const [];
  bool _isSearchingFoods = false;
  bool _isTotalCaloriesManual = false;
  bool _isTotalProteinManual = false;
  bool _isSaving = false;
  int _foodSearchRequestId = 0;

  bool get _isEditing => widget.mode == MealRecordFormMode.edit;

  bool get _hasFixedMealType =>
      widget.mode == MealRecordFormMode.add && widget.defaultMealType != null;

  double? get _amount => _parseNumber(_amountController.text);

  double? get _caloriesPer100 => _parseNumber(_caloriesPer100Controller.text);

  double? get _proteinPer100 => _parseNumber(_proteinPer100Controller.text);

  int? get _totalCalories {
    final value = _parseNumber(_totalCaloriesController.text);
    return value?.round();
  }

  double? get _totalProtein => _parseNumber(_totalProteinController.text);

  String get _recordDateKey =>
      MealRecordRepository.formatRecordDate(_recordDate);

  @override
  void initState() {
    super.initState();
    final record = widget.record;
    _mealType = record == null
        ? widget.defaultMealType ?? MealType.breakfast
        : MealType.fromValue(record.mealType);
    _recordDate = record == null
        ? DateTime.now()
        : _parseDateKey(record.recordDate);
    _unit = record?.unit ?? 'g';
    _selectedFoodId = record?.foodId;
    _isTotalCaloriesManual = record != null;
    _isTotalProteinManual = record?.totalProtein != null;
    _foodNameController = TextEditingController(text: record?.foodName ?? '');
    _amountController = TextEditingController(
      text: record == null ? '' : _formatNumber(record.amount),
    );
    _caloriesPer100Controller = TextEditingController(
      text: record == null ? '' : _formatNumber(record.caloriesPer100),
    );
    _proteinPer100Controller = TextEditingController(
      text: _formatOptionalNumber(record?.proteinPer100),
    );
    _totalCaloriesController = TextEditingController(
      text: record?.totalCalories.toString() ?? '',
    );
    _totalProteinController = TextEditingController(
      text: _formatOptionalNumber(record?.totalProtein),
    );
    _noteController = TextEditingController(text: record?.note ?? '');
  }

  @override
  void dispose() {
    _foodNameController.dispose();
    _amountController.dispose();
    _caloriesPer100Controller.dispose();
    _proteinPer100Controller.dispose();
    _totalCaloriesController.dispose();
    _totalProteinController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '编辑饮食' : '添加饮食'),
        actions: [
          if (_isEditing)
            IconButton(
              onPressed: _isSaving ? null : _confirmDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: '删除记录',
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (!_hasFixedMealType) ...[
                Text(
                  '餐别',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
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
              ] else
                InputChip(
                  avatar: const Icon(Icons.restaurant_menu_rounded),
                  label: Text(_mealType.label),
                  onPressed: null,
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
                        onChanged: _onFoodNameChanged,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '请输入食物名称';
                          }
                          return null;
                        },
                      ),
                      if (_isSearchingFoods || _foodSuggestions.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _FoodSuggestions(
                            foods: _foodSuggestions,
                            isLoading: _isSearchingFoods,
                            onSelect: _selectFood,
                          ),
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
                              onChanged: (_) {
                                _autoCalculateTotal();
                                _autoCalculateTotalProtein();
                              },
                              validator: (value) {
                                final amount = _parseNumber(value);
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
                                DropdownMenuItem(value: '份', child: Text('份')),
                                DropdownMenuItem(value: '个', child: Text('个')),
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
                        onChanged: (_) => _autoCalculateTotal(),
                        validator: (value) {
                          final calories = _parseNumber(value);
                          if (calories == null || calories <= 0) {
                            return '每 100g/ml 热量必须大于 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _proteinPer100Controller,
                        decoration: const InputDecoration(
                          labelText: '每 100g/ml 蛋白质',
                          suffixText: 'g',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [_decimalInputFormatter],
                        textInputAction: TextInputAction.next,
                        onChanged: (_) {
                          _autoCalculateTotal();
                          _autoCalculateTotalProtein();
                        },
                        validator: (value) {
                          final protein = _parseNumber(value);
                          if (value != null &&
                              value.trim().isNotEmpty &&
                              (protein == null || protein < 0)) {
                            return '蛋白质不能小于 0';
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
                        onChanged: (value) {
                          _isTotalCaloriesManual = value.trim().isNotEmpty;
                          setState(() {});
                        },
                        validator: (value) {
                          final total = int.tryParse(value?.trim() ?? '');
                          if (total == null || total <= 0) {
                            return '总热量必须大于 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _totalProteinController,
                        decoration: const InputDecoration(
                          labelText: '总蛋白质',
                          suffixText: 'g',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [_decimalInputFormatter],
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          _isTotalProteinManual = value.trim().isNotEmpty;
                          setState(() {});
                        },
                        validator: (value) {
                          final protein = _parseNumber(value);
                          if (value != null &&
                              value.trim().isNotEmpty &&
                              (protein == null || protein < 0)) {
                            return '蛋白质不能小于 0';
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
                        subtitle: Text(_recordDateKey),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _pickDate,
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
                        '${_totalCalories ?? 0} kcal',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _isSaving ? null : _confirmDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('删除记录'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                  ),
                ),
              ],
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

  Future<void> _onFoodNameChanged(String value) async {
    _selectedFoodId = null;
    final keyword = value.trim();
    final requestId = ++_foodSearchRequestId;

    if (keyword.isEmpty) {
      setState(() {
        _foodSuggestions = const [];
        _isSearchingFoods = false;
      });
      return;
    }

    setState(() => _isSearchingFoods = true);
    try {
      final foods = await ref.read(foodRepositoryProvider).searchFoods(keyword);
      if (!mounted || requestId != _foodSearchRequestId) {
        return;
      }
      setState(() {
        _foodSuggestions = foods.take(5).toList();
        _isSearchingFoods = false;
      });
    } catch (_) {
      if (!mounted || requestId != _foodSearchRequestId) {
        return;
      }
      setState(() {
        _foodSuggestions = const [];
        _isSearchingFoods = false;
      });
    }
  }

  void _selectFood(Food food) {
    _selectedFoodId = food.id;
    _foodSearchRequestId++;
    _foodNameController.text = food.name;
    _unit = food.unit;
    _caloriesPer100Controller.text = _formatNumber(food.caloriesPer100);
    _proteinPer100Controller.text = _formatOptionalNumber(food.protein);

    if (food.defaultAmount != null && _amountController.text.trim().isEmpty) {
      _amountController.text = _formatNumber(food.defaultAmount!);
    }

    setState(() {
      _foodSuggestions = const [];
      _isSearchingFoods = false;
    });
    _autoCalculateTotal();
    _autoCalculateTotalProtein();
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    final validationError = validateMealRecordFormInput(
      MealRecordFormInput(
        foodName: _foodNameController.text,
        amount: _amount,
        caloriesPer100: _caloriesPer100,
        totalCalories: _totalCalories,
        proteinPer100: _proteinPer100,
        totalProtein: _totalProtein,
      ),
    );
    if (!formValid || validationError != null) {
      if (validationError != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(validationError)));
      }
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repository = ref.read(mealRecordRepositoryProvider);
      if (_isEditing) {
        final record = widget.record!;
        await repository.updateMealRecord(
          id: record.id,
          foodId: _selectedFoodId,
          foodName: _foodNameController.text,
          mealType: _mealType.value,
          amount: _amount!,
          unit: _unit,
          caloriesPer100: _caloriesPer100!,
          proteinPer100: _proteinPer100,
          totalCalories: _totalCalories!,
          totalProtein: _totalProtein,
          recordDate: _recordDateKey,
          note: _noteController.text,
        );
      } else {
        await repository.insertMealRecord(
          foodId: _selectedFoodId,
          foodName: _foodNameController.text,
          mealType: _mealType.value,
          amount: _amount!,
          unit: _unit,
          caloriesPer100: _caloriesPer100!,
          proteinPer100: _proteinPer100,
          totalCalories: _totalCalories!,
          totalProtein: _totalProtein,
          recordDate: _recordDateKey,
          note: _noteController.text,
        );
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_isEditing ? '记录已更新' : '饮食记录已保存')));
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

  Future<void> _confirmDelete() async {
    final record = widget.record;
    if (record == null) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('删除记录'),
          content: Text('确定删除「${record.foodName}」这条饮食记录吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('删除'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(mealRecordRepositoryProvider).deleteMealRecord(record.id);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('记录已删除')));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败：$error')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _autoCalculateTotal() {
    if (_isTotalCaloriesManual) {
      setState(() {});
      return;
    }

    final amount = _amount;
    final caloriesPer100 = _caloriesPer100;
    if (amount == null ||
        amount <= 0 ||
        caloriesPer100 == null ||
        caloriesPer100 <= 0) {
      _totalCaloriesController.clear();
      setState(() {});
      return;
    }

    _totalCaloriesController.text = calculateTotalCalories(
      amount: amount,
      caloriesPer100: caloriesPer100,
    ).toString();
    setState(() {});
  }

  void _autoCalculateTotalProtein() {
    if (_isTotalProteinManual) {
      setState(() {});
      return;
    }

    final amount = _amount;
    final proteinPer100 = _proteinPer100;
    if (amount == null ||
        amount <= 0 ||
        proteinPer100 == null ||
        proteinPer100 < 0) {
      _totalProteinController.clear();
      setState(() {});
      return;
    }

    _totalProteinController.text = _formatNumber(
      calculateTotalProtein(amount: amount, proteinPer100: proteinPer100),
    );
    setState(() {});
  }
}

class _FoodSuggestions extends StatelessWidget {
  const _FoodSuggestions({
    required this.foods,
    required this.isLoading,
    required this.onSelect,
  });

  final List<Food> foods;
  final bool isLoading;
  final ValueChanged<Food> onSelect;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (isLoading && foods.isEmpty) {
      return const LinearProgressIndicator(minHeight: 2);
    }

    if (foods.isEmpty) {
      return const SizedBox.shrink();
    }

    return Material(
      color: colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final food in foods)
            ListTile(
              dense: true,
              title: Text(food.name),
              subtitle: Text(_foodSubtitle(food)),
              trailing: const Icon(Icons.north_west_rounded),
              onTap: () => onSelect(food),
            ),
        ],
      ),
    );
  }

  static String _foodSubtitle(Food food) {
    final parts = <String>[
      '每 100${food.unit} ${_formatNumber(food.caloriesPer100)} kcal',
    ];
    if (food.protein != null) {
      parts.add('蛋白质 ${_formatNumber(food.protein!)}g');
    }
    if (food.defaultAmount != null) {
      parts.add('默认 ${_formatNumber(food.defaultAmount!)}${food.unit}');
    }
    return parts.join(' · ');
  }
}

double? _parseNumber(String? value) {
  final normalized = value?.trim().replaceAll(',', '.') ?? '';
  if (normalized.isEmpty) {
    return null;
  }
  return double.tryParse(normalized);
}

DateTime _parseDateKey(String value) {
  return DateTime.tryParse(value) ?? DateTime.now();
}

String _formatNumber(double value) {
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value.toStringAsFixed(2);
}

String _formatOptionalNumber(double? value) {
  if (value == null) {
    return '';
  }
  return _formatNumber(value);
}

final _decimalInputFormatter = FilteringTextInputFormatter.allow(
  RegExp(r'^\d*[\.,]?\d{0,2}'),
);
