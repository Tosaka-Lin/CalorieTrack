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

  Future<List<Food>> searchFoods(String keyword) {
    final trimmedKeyword = keyword.trim();
    final query = _database.select(_database.foods)
      ..orderBy([(table) => OrderingTerm.asc(table.name)]);

    if (trimmedKeyword.isNotEmpty) {
      query.where((table) => table.name.like('%$trimmedKeyword%'));
    }

    return query.get();
  }

  Future<int> insertFood({
    required String name,
    required String unit,
    required double caloriesPer100,
    double? defaultAmount,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _database
        .into(_database.foods)
        .insert(
          FoodsCompanion.insert(
            name: name.trim(),
            unit: Value(unit.trim()),
            caloriesPer100: caloriesPer100,
            defaultAmount: Value(defaultAmount),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<int> updateFood({
    required int id,
    required String name,
    required String unit,
    required double caloriesPer100,
    double? defaultAmount,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (_database.update(
      _database.foods,
    )..where((table) => table.id.equals(id))).write(
      FoodsCompanion(
        name: Value(name.trim()),
        unit: Value(unit.trim()),
        caloriesPer100: Value(caloriesPer100),
        defaultAmount: Value(defaultAmount),
        updatedAt: Value(now),
      ),
    );
  }

  Future<int> deleteFood(int id) {
    return (_database.delete(
      _database.foods,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<void> seedDefaultFoodsIfNeeded() async {
    final existingCount = await _database.select(_database.foods).get();
    if (existingCount.isNotEmpty) {
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final defaultFoods = [
      _DefaultFood('米饭', 'g', 116, 100),
      _DefaultFood('鸡蛋', 'g', 143, 50),
      _DefaultFood('牛奶', 'ml', 54, 250),
      _DefaultFood('鸡胸肉', 'g', 165, 100),
      _DefaultFood('苹果', 'g', 52, 180),
      _DefaultFood('香蕉', 'g', 89, 120),
      _DefaultFood('面条', 'g', 137, 100),
      _DefaultFood('牛肉', 'g', 250, 100),
      _DefaultFood('豆腐', 'g', 76, 100),
      _DefaultFood('酸奶', 'g', 70, 100),
    ];

    await _database.batch((batch) {
      batch.insertAll(
        _database.foods,
        defaultFoods.map((food) {
          return FoodsCompanion.insert(
            name: food.name,
            unit: Value(food.unit),
            caloriesPer100: food.caloriesPer100,
            defaultAmount: Value(food.defaultAmount),
            createdAt: now,
            updatedAt: now,
          );
        }).toList(),
      );
    });
  }
}

class _DefaultFood {
  const _DefaultFood(
    this.name,
    this.unit,
    this.caloriesPer100,
    this.defaultAmount,
  );

  final String name;
  final String unit;
  final double caloriesPer100;
  final double defaultAmount;
}
