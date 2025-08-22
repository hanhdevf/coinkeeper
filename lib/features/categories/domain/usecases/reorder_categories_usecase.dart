import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/core/usecase/usecase.dart';
import 'package:coinkeeper/features/categories/domain/repositories/category_repository.dart';
import 'package:fpdart/fpdart.dart';

class ReorderCategoriesUseCase implements UseCase<bool, List<int>> {
  ReorderCategoriesUseCase(this._repo);

  final CategoryRepository _repo;

  @override
  Future<Either<Failure, bool>> call(List<int> orderedIds) =>
      _repo.reorderByIds(orderedIds);
}

