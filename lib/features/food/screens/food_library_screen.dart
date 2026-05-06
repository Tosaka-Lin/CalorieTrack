import 'package:flutter/material.dart';

import '../../../shared/widgets/empty_state.dart';

class FoodLibraryScreen extends StatelessWidget {
  const FoodLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('食物库'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.add_rounded),
            tooltip: '新增食物',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: '搜索常用食物',
                ),
                onChanged: (_) {},
              ),
            ),
            const Expanded(
              child: EmptyState(
                icon: Icons.restaurant_menu_rounded,
                title: '还没有常用食物',
                message: '把常吃的食物存起来，下次记录会更快。',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
