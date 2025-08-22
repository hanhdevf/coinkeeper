import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/core/usecase/usecase.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:coinkeeper/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetTransactionsUseCase
    implements
        UseCase<Stream<Either<Failure, List<TransactionEntity>>>, NoParams> {
  GetTransactionsUseCase(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Either<Failure, Stream<Either<Failure, List<TransactionEntity>>>>>
  call(NoParams params) async {
    // Wrap the stream in Right so caller can listen
    return right(_repository.watchAll());
  }
}
