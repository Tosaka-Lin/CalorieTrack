import 'package:flutter/material.dart';

import '../../../shared/widgets/empty_state.dart';

class EmptyFoodState extends StatelessWidget {
  const EmptyFoodState({
    required this.isSearching,
    required this.onAdd,
    super.key,
  });

  final bool isSearching;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    if (isSearching) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: '没有找到食物',
        message: '换个关键词试试，或新增一个常用食物。',
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EmptyState(
              icon: Icons.restaurant_menu_rounded,
              title: '还没有常用食物',
              message: '把常吃的食物保存起来，下次记录会更快。',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('新增食物'),
            ),
          ],
        ),
      ),
    );
  }
}
