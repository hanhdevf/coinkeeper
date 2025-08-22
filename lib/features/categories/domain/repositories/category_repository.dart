import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:fpdart/fpdart.dart';

abstract class CategoryRepository {
  Stream<Either<Failure, List<CategoryEntity>>> watchAll();
  Future<Either<Failure, int>> add({
    required String name,
    required int iconCode,
    required int colorValue,
  });
  Future<Either<Failure, bool>> update({
    required int id,
    required String name,
    required int iconCode,
    required int colorValue,
  });
  Future<Either<Failure, int>> delete(int id);
  Future<Either<Failure, bool>> reorderByIds(List<int> orderedIds);
}
