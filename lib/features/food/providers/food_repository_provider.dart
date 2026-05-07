import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../repositories/food_repository.dart';

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  return FoodRepository(ref.watch(appDatabaseProvider));
});

class FoodSearchKeywordController extends Notifier<String> {
  @override
  String build() {
    return '';
  }

  void update(String value) {
    state = value;
  }
}

final foodSearchKeywordProvider =
    NotifierProvider.autoDispose<FoodSearchKeywordController, String>(
      FoodSearchKeywordController.new,
    );

final foodsProvider = StreamProvider.autoDispose<List<Food>>((ref) {
  final keyword = ref.watch(foodSearchKeywordProvider);
  return ref.watch(foodRepositoryProvider).watchFoodsByKeyword(keyword);
});
