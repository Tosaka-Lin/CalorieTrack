import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_view.dart';
import '../providers/food_repository_provider.dart';
import '../widgets/empty_food_state.dart';
import '../widgets/food_list_tile.dart';
import 'food_form_screen.dart';
import 'quick_add_food_screen.dart';

class FoodLibraryScreen extends ConsumerStatefulWidget {
  const FoodLibraryScreen({super.key});

  @override
  ConsumerState<FoodLibraryScreen> createState() => _FoodLibraryScreenState();
}

class _FoodLibraryScreenState extends ConsumerState<FoodLibraryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(foodSearchKeywordProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final foodsAsync = ref.watch(foodsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('食物'),
        actions: [
          IconButton(
            onPressed: () => _openFoodForm(context),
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
                controller: _searchController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: '搜索常用食物',
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close_rounded),
                          tooltip: '清除搜索',
                        ),
                ),
                textInputAction: TextInputAction.search,
                onChanged: (value) {
                  setState(() {});
                  ref.read(foodSearchKeywordProvider.notifier).update(value);
                },
              ),
            ),
            Expanded(
              child: foodsAsync.when(
                data: (foods) {
                  if (foods.isEmpty) {
                    return EmptyFoodState(
                      isSearching: _searchController.text.trim().isNotEmpty,
                      onAdd: () => _openFoodForm(context),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemBuilder: (context, index) {
                      final food = foods[index];
                      return FoodListTile(
                        food: food,
                        onTap: () => _openQuickAdd(context, food),
                        onEdit: () => _openFoodForm(context, food: food),
                        onDelete: () => _confirmDelete(context, food),
                      );
                    },
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemCount: foods.length,
                  );
                },
                loading: () => const LoadingView(),
                error: (error, stackTrace) =>
                    ErrorState(title: '食物加载失败', message: error.toString()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
    ref.read(foodSearchKeywordProvider.notifier).update('');
  }

  Future<void> _openFoodForm(BuildContext context, {Food? food}) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => FoodFormScreen(food: food)));
  }

  Future<void> _openQuickAdd(BuildContext context, Food food) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => QuickAddFoodScreen(food: food)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Food food) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('删除食物'),
          content: Text('确定删除「${food.name}」吗？已有饮食记录不会被删除。'),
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

    if (confirmed != true || !context.mounted) {
      return;
    }

    await ref.read(foodRepositoryProvider).deleteFood(food.id);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('食物已删除')));
  }
}
