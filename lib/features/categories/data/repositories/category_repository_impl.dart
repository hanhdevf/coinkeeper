import 'package:coinkeeper/core/database/app_database.dart';
import 'package:coinkeeper/core/database/daos/category_dao.dart';
import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/categories/domain/repositories/category_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:fpdart/fpdart.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._dao);

  final CategoryDao _dao;

  @override
  Stream<Either<Failure, List<CategoryEntity>>> watchAll() async* {
    try {
      await for (final rows in _dao.watchAllCategories()) {
        yield right(
          rows
              .map(
                (e) => CategoryEntity(
                  id: e.id,
                  name: e.name,
                  iconCode: e.iconCode,
                  colorValue: e.colorValue,
                  sortOrder: e.sortOrder,
                ),
              )
              .toList(),
        );
      }
    } catch (e, s) {
      yield left(
        DatabaseFailure('Failed to watch categories', cause: e, stackTrace: s),
      );
    }
  }

  @override
  Future<Either<Failure, int>> add({
    required String name,
    required int iconCode,
    required int colorValue,
  }) async {
    try {
      // Determine initial sort order as max(sortOrder)+1
      final all = await _dao.getAllCategories();
      final nextOrder = (all.isEmpty)
          ? 0
          : (all.map((e) => e.sortOrder).reduce((a, b) => a > b ? a : b) + 1);
      final id = await _dao.insertCategory(
        CategoriesCompanion.insert(
          name: name,
          iconCode: Value(iconCode),
          colorValue: Value(colorValue),
          sortOrder: Value(nextOrder),
        ),
      );
      return right(id);
    } catch (e, s) {
      return left(
        DatabaseFailure('Failed to add category', cause: e, stackTrace: s),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> update({
    required int id,
    required String name,
    required int iconCode,
    required int colorValue,
  }) async {
    try {
      final affected = await _dao.updateCategory(
        CategoriesCompanion(
          id: Value(id),
          name: Value(name),
          iconCode: Value(iconCode),
          colorValue: Value(colorValue),
        ),
      );
      return right(affected > 0);
    } catch (e, s) {
      return left(
        DatabaseFailure('Failed to update category', cause: e, stackTrace: s),
      );
    }
  }

  @override
  Future<Either<Failure, int>> delete(int id) async {
    try {
      final count = await _dao.deleteCategoryById(id);
      return right(count);
    } catch (e, s) {
      return left(
        DatabaseFailure('Failed to delete category', cause: e, stackTrace: s),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> reorderByIds(List<int> orderedIds) async {
    try {
      final map = <int, int>{};
      for (var i = 0; i < orderedIds.length; i++) {
        map[orderedIds[i]] = i;
      }
      await _dao.updateSortOrders(map);
      return right(true);
    } catch (e, s) {
      return left(
        DatabaseFailure(
          'Failed to reorder categories',
          cause: e,
          stackTrace: s,
        ),
      );
    }
  }
}
