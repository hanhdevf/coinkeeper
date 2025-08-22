import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/core/usecase/usecase.dart';
import 'package:coinkeeper/features/categories/domain/repositories/category_repository.dart';
import 'package:fpdart/fpdart.dart';

class AddCategoryParams {
  const AddCategoryParams({
    required this.name,
    required this.iconCode,
    required this.colorValue,
  });

  final String name;
  final int iconCode;
  final int colorValue;
}

class AddCategoryUseCase implements UseCase<int, AddCategoryParams> {
  AddCategoryUseCase(this._repo);

  final CategoryRepository _repo;

  @override
  Future<Either<Failure, int>> call(AddCategoryParams params) => _repo.add(
    name: params.name,
    iconCode: params.iconCode,
    colorValue: params.colorValue,
  );
}
