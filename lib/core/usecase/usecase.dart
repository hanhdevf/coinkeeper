import 'package:coinkeeper/core/error/failure.dart';
import 'package:fpdart/fpdart.dart';

/// Generic use case contract
abstract class UseCase<Output, Params> {
  Future<Either<Failure, Output>> call(Params params);
}

/// Represent no parameters for a use case
class NoParams {
  const NoParams();
}
