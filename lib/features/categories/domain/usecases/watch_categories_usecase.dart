import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/core/usecase/usecase.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/categories/domain/repositories/category_repository.dart';
import 'package:fpdart/fpdart.dart';

class WatchCategoriesUseCase
    implements
        UseCase<Stream<Either<Failure, List<CategoryEntity>>>, NoParams> {
  WatchCategoriesUseCase(this._repo);

  final CategoryRepository _repo;

  @override
  Future<Either<Failure, Stream<Either<Failure, List<CategoryEntity>>>>> call(
    NoParams params,
  ) async {
    return right(_repo.watchAll());
  }
}
