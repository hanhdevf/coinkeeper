import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/core/usecase/usecase.dart';
import 'package:coinkeeper/features/categories/domain/repositories/category_repository.dart';
import 'package:fpdart/fpdart.dart';

class DeleteCategoryUseCase implements UseCase<int, int> {
  DeleteCategoryUseCase(this._repo);

  final CategoryRepository _repo;

  @override
  Future<Either<Failure, int>> call(int id) => _repo.delete(id);
}
