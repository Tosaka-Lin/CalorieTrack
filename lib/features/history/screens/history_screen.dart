import 'package:flutter/material.dart';

import '../../../shared/widgets/empty_state.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: _HistoryAppBar(),
      body: SafeArea(
        child: EmptyState(
          icon: Icons.edit_calendar_rounded,
          title: '暂无记录',
          message: '开始记录后，每天的饮食和热量会整理在这里。',
        ),
      ),
    );
  }
}

class _HistoryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _HistoryAppBar();

  @override
  Widget build(BuildContext context) {
    return AppBar(title: const Text('记录'));
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
