import 'package:flutter/material.dart';

class ResetDataDialog extends StatelessWidget {
  const ResetDataDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('重置全部数据'),
      content: const Text('此操作会清空所有饮食记录和食物库，并恢复默认设置。确定继续吗？'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('确认重置'),
        ),
      ],
    );
  }
}
