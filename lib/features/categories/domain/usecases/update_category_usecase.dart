import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/core/usecase/usecase.dart';
import 'package:coinkeeper/features/categories/domain/repositories/category_repository.dart';
import 'package:fpdart/fpdart.dart';

class UpdateCategoryParams {
  const UpdateCategoryParams({
    required this.id,
    required this.name,
    required this.iconCode,
    required this.colorValue,
  });
  final int id;
  final String name;
  final int iconCode;
  final int colorValue;
}

class UpdateCategoryUseCase implements UseCase<bool, UpdateCategoryParams> {
  UpdateCategoryUseCase(this._repo);

  final CategoryRepository _repo;

  @override
  Future<Either<Failure, bool>> call(UpdateCategoryParams params) =>
      _repo.update(
        id: params.id,
        name: params.name,
        iconCode: params.iconCode,
        colorValue: params.colorValue,
      );
}
