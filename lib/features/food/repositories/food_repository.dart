import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class FoodRepository {
  FoodRepository(this._database);

  final AppDatabase _database;

  Stream<List<Food>> watchFoods() {
    final query = _database.select(_database.foods)
      ..orderBy([(table) => OrderingTerm.asc(table.name)]);
    return query.watch();
  }

  Stream<List<Food>> watchFoodsByKeyword(String keyword) {
    final trimmedKeyword = keyword.trim();
    final query = _database.select(_database.foods)
      ..orderBy([(table) => OrderingTerm.asc(table.name)]);

    if (trimmedKeyword.isNotEmpty) {
      query.where(
        (table) =>
            table.name.like('%$trimmedKeyword%') |
            table.brand.like('%$trimmedKeyword%'),
      );
    }

    return query.watch();
  }

  Future<List<Food>> searchFoods(String keyword) {
    final trimmedKeyword = keyword.trim();
    final query = _database.select(_database.foods)
      ..orderBy([(table) => OrderingTerm.asc(table.name)]);

    if (trimmedKeyword.isNotEmpty) {
      query.where(
        (table) =>
            table.name.like('%$trimmedKeyword%') |
            table.brand.like('%$trimmedKeyword%'),
      );
    }

    return query.get();
  }

  Future<int> insertFood({
    required String name,
    String? brand,
    required String unit,
    required double caloriesPer100,
    double? protein,
    double? carbs,
    double? fat,
    double? defaultAmount,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _database
        .into(_database.foods)
        .insert(
          FoodsCompanion.insert(
            name: name.trim(),
            brand: Value(_nullIfBlank(brand)),
            unit: Value(unit.trim()),
            caloriesPer100: caloriesPer100,
            protein: Value(protein),
            carbs: Value(carbs),
            fat: Value(fat),
            defaultAmount: Value(defaultAmount),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<int> updateFood({
    required int id,
    required String name,
    String? brand,
    required String unit,
    required double caloriesPer100,
    double? protein,
    double? carbs,
    double? fat,
    double? defaultAmount,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (_database.update(
      _database.foods,
    )..where((table) => table.id.equals(id))).write(
      FoodsCompanion(
        name: Value(name.trim()),
        brand: Value(_nullIfBlank(brand)),
        unit: Value(unit.trim()),
        caloriesPer100: Value(caloriesPer100),
        protein: Value(protein),
        carbs: Value(carbs),
        fat: Value(fat),
        defaultAmount: Value(defaultAmount),
        updatedAt: Value(now),
      ),
    );
  }

  Future<int> deleteFood(int id) {
    return _database.transaction(() async {
      await (_database.update(_database.mealRecords)
            ..where((table) => table.foodId.equals(id)))
          .write(const MealRecordsCompanion(foodId: Value(null)));

      return (_database.delete(
        _database.foods,
      )..where((table) => table.id.equals(id))).go();
    });
  }

  Future<void> seedDefaultFoodsIfNeeded() async {
    final existingFoods = await _database.select(_database.foods).get();
    if (existingFoods.isNotEmpty) {
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    // These nutrition values are common reference estimates per 100 g/ml.
    // They are for everyday meal logging only and are not medical advice.
    final defaultFoods = [
      _DefaultFood('米饭', 'g', 116, 2.6, 25.9, 0.3, 150),
      _DefaultFood('面条', 'g', 137, 4.5, 25.0, 1.0, 150),
      _DefaultFood('馒头', 'g', 223, 7.0, 47.0, 1.1, 100),
      _DefaultFood('全麦面包', 'g', 247, 13.0, 41.0, 4.2, 60),
      _DefaultFood('燕麦', 'g', 389, 16.9, 66.3, 6.9, 40),
      _DefaultFood('红薯', 'g', 86, 1.6, 20.1, 0.1, 150),
      _DefaultFood('玉米', 'g', 112, 3.4, 22.8, 1.2, 120),
      _DefaultFood('糙米饭', 'g', 111, 2.6, 23.0, 0.9, 150),
      _DefaultFood('小米粥', 'g', 46, 1.4, 8.4, 0.7, 250),
      _DefaultFood('意面', 'g', 158, 5.8, 30.9, 0.9, 150),
      _DefaultFood('鸡蛋', 'g', 143, 12.6, 0.7, 9.5, 50),
      _DefaultFood('鸡胸肉', 'g', 165, 31.0, 0.0, 3.6, 100),
      _DefaultFood('牛肉', 'g', 250, 26.0, 0.0, 15.0, 100),
      _DefaultFood('猪肉', 'g', 242, 27.0, 0.0, 14.0, 100),
      _DefaultFood('鱼肉', 'g', 120, 20.0, 0.0, 4.0, 100),
      _DefaultFood('虾', 'g', 99, 24.0, 0.2, 0.3, 100),
      _DefaultFood('豆腐', 'g', 76, 8.0, 1.9, 4.8, 100),
      _DefaultFood('豆浆', 'ml', 31, 3.0, 1.2, 1.6, 250),
      _DefaultFood('鸡腿肉', 'g', 177, 24.0, 0.0, 8.0, 100),
      _DefaultFood('三文鱼', 'g', 208, 20.4, 0.0, 13.4, 100),
      _DefaultFood('金枪鱼', 'g', 132, 28.0, 0.0, 1.3, 100),
      _DefaultFood('牛奶', 'ml', 54, 3.3, 5.0, 3.2, 250),
      _DefaultFood('酸奶', 'g', 70, 3.5, 8.0, 2.5, 180),
      _DefaultFood('奶酪', 'g', 402, 25.0, 1.3, 33.0, 30),
      _DefaultFood('低脂牛奶', 'ml', 42, 3.4, 5.0, 1.0, 250),
      _DefaultFood('希腊酸奶', 'g', 97, 9.0, 3.9, 5.0, 150),
      _DefaultFood('苹果', 'g', 52, 0.3, 13.8, 0.2, 180),
      _DefaultFood('香蕉', 'g', 89, 1.1, 22.8, 0.3, 120),
      _DefaultFood('橙子', 'g', 47, 0.9, 11.8, 0.1, 180),
      _DefaultFood('葡萄', 'g', 69, 0.7, 18.1, 0.2, 100),
      _DefaultFood('草莓', 'g', 32, 0.7, 7.7, 0.3, 150),
      _DefaultFood('蓝莓', 'g', 57, 0.7, 14.5, 0.3, 100),
      _DefaultFood('梨', 'g', 57, 0.4, 15.2, 0.1, 180),
      _DefaultFood('西瓜', 'g', 30, 0.6, 7.6, 0.2, 200),
      _DefaultFood('猕猴桃', 'g', 61, 1.1, 14.7, 0.5, 100),
      _DefaultFood('西兰花', 'g', 34, 2.8, 6.6, 0.4, 100),
      _DefaultFood('菠菜', 'g', 23, 2.9, 3.6, 0.4, 100),
      _DefaultFood('生菜', 'g', 15, 1.4, 2.9, 0.2, 100),
      _DefaultFood('番茄', 'g', 18, 0.9, 3.9, 0.2, 150),
      _DefaultFood('黄瓜', 'g', 16, 0.7, 3.6, 0.1, 150),
      _DefaultFood('胡萝卜', 'g', 41, 0.9, 9.6, 0.2, 100),
      _DefaultFood('土豆', 'g', 77, 2.0, 17.5, 0.1, 150),
      _DefaultFood('白菜', 'g', 13, 1.5, 2.4, 0.2, 150),
      _DefaultFood('青椒', 'g', 20, 0.9, 4.6, 0.2, 100),
      _DefaultFood('花生', 'g', 567, 25.8, 16.1, 49.2, 30),
      _DefaultFood('杏仁', 'g', 579, 21.2, 21.6, 49.9, 25),
      _DefaultFood('核桃', 'g', 654, 15.2, 13.7, 65.2, 25),
      _DefaultFood('薯片', 'g', 536, 7.0, 53.0, 34.0, 30),
      _DefaultFood('巧克力', 'g', 546, 4.9, 61.0, 31.0, 30),
      _DefaultFood('瓜子', 'g', 584, 20.8, 20.0, 51.5, 25),
      _DefaultFood('可乐', 'ml', 42, 0.0, 10.6, 0.0, 330),
      _DefaultFood('橙汁', 'ml', 45, 0.7, 10.4, 0.2, 250),
      _DefaultFood('咖啡', 'ml', 2, 0.1, 0.0, 0.0, 250),
      _DefaultFood('奶茶', 'ml', 60, 1.0, 9.0, 2.0, 500),
      _DefaultFood('绿茶', 'ml', 1, 0.0, 0.0, 0.0, 300),
      _DefaultFood('啤酒', 'ml', 43, 0.5, 3.6, 0.0, 330),
    ];

    await _database.batch((batch) {
      batch.insertAll(
        _database.foods,
        defaultFoods.map((food) {
          return FoodsCompanion.insert(
            name: food.name,
            unit: Value(food.unit),
            caloriesPer100: food.caloriesPer100,
            protein: Value(food.proteinPer100),
            carbs: Value(food.carbsPer100),
            fat: Value(food.fatPer100),
            defaultAmount: Value(food.defaultAmount),
            createdAt: now,
            updatedAt: now,
          );
        }).toList(),
      );
    });
  }

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}

class _DefaultFood {
  const _DefaultFood(
    this.name,
    this.unit,
    this.caloriesPer100,
    this.proteinPer100,
    this.carbsPer100,
    this.fatPer100,
    this.defaultAmount,
  );

  final String name;
  final String unit;
  final double caloriesPer100;
  final double proteinPer100;
  final double carbsPer100;
  final double fatPer100;
  final double defaultAmount;
}
