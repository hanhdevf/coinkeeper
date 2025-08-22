import 'package:coinkeeper/core/database/app_database.dart';
import 'package:coinkeeper/core/database/tables/categories_table.dart';
import 'package:drift/drift.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Future<int> insertCategory(CategoriesCompanion entity) =>
      into(categories).insert(entity);

  Future<List<CategoryEntry>> getAllCategories() {
    return (select(categories)..orderBy([
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.asc(t.id),
        ]))
        .get();
  }

  Stream<List<CategoryEntry>> watchAllCategories() {
    final query = select(categories)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch();
  }

  Future<int> updateCategory(CategoriesCompanion entity) {
    assert(entity.id.present, 'id is required to update Category');
    return (update(
      categories,
    )..where((tbl) => tbl.id.equals(entity.id.value))).write(
      CategoriesCompanion(
        name: entity.name,
        iconCode: entity.iconCode,
        colorValue: entity.colorValue,
      ),
    );
  }

  Future<int> deleteCategoryById(int id) =>
      (delete(categories)..where((tbl) => tbl.id.equals(id))).go();

  Future<void> updateSortOrders(Map<int, int> idToOrder) async {
    await transaction(() async {
      for (final entry in idToOrder.entries) {
        await (update(categories)..where((t) => t.id.equals(entry.key))).write(
          CategoriesCompanion(sortOrder: Value(entry.value)),
        );
      }
    });
  }
}
