import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:coinkeeper/features/transactions/domain/usecases/add_transaction_usecase.dart';
import 'package:coinkeeper/features/transactions/domain/usecases/update_transaction_usecase.dart';
import 'package:fpdart/fpdart.dart';

abstract class TransactionRepository {
  Stream<Either<Failure, List<TransactionEntity>>> watchAll();
  Future<Either<Failure, List<TransactionEntity>>> getAll();
  Future<Either<Failure, int>> add(AddTransactionParams params);
  Future<Either<Failure, bool>> update(UpdateTransactionParams params);
  Future<Either<Failure, int>> delete(int id);
  Future<Either<Failure, int>> deleteMany(List<int> ids);
  Future<Either<Failure, bool>> changeCategoryMany({
    required List<int> ids,
    required int categoryId,
  });
}
