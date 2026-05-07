import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CalorieGoalDialog extends StatefulWidget {
  const CalorieGoalDialog({required this.initialGoal, super.key});

  final int initialGoal;

  @override
  State<CalorieGoalDialog> createState() => _CalorieGoalDialogState();
}

class _CalorieGoalDialogState extends State<CalorieGoalDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialGoal.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('每日目标'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          decoration: const InputDecoration(
            labelText: '目标卡路里',
            suffixText: 'kcal',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autofocus: true,
          validator: (value) {
            final goal = int.tryParse(value?.trim() ?? '');
            if (goal == null || goal <= 0) {
              return '目标必须大于 0';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) {
              return;
            }
            Navigator.of(context).pop(int.parse(_controller.text.trim()));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}
