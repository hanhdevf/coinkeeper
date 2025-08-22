import 'package:coinkeeper/core/database/app_database.dart';
import 'package:coinkeeper/core/database/daos/transaction_dao.dart';
import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/transactions/data/mappers/transaction_mapper.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:coinkeeper/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:coinkeeper/features/transactions/domain/usecases/add_transaction_usecase.dart';
import 'package:coinkeeper/features/transactions/domain/usecases/update_transaction_usecase.dart';
import 'package:drift/drift.dart' show Value;
import 'package:fpdart/fpdart.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._transactionDao);

  final TransactionDao _transactionDao;

  @override
  Stream<Either<Failure, List<TransactionEntity>>> watchAll() async* {
    try {
      await for (final rows
          in _transactionDao.watchTransactionsWithCategory()) {
        yield right(rows.map((e) => e.toEntity()).toList());
      }
    } catch (e, s) {
      yield left(
        DatabaseFailure(
          'Failed to watch transactions',
          cause: e,
          stackTrace: s,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getAll() async {
    try {
      final rows = await _transactionDao.getAllTransactions();
      // getAll() here does not include category; in a real app you may write a query to join.
      // For now we fallback to unknown category entries.
      final entities = rows
          .map(
            (tx) => TransactionEntity(
              id: tx.id,
              title: tx.title,
              amount: tx.amount,
              isExpense: tx.isExpense,
              date: tx.date,
              category: const CategoryEntity(
                id: -1,
                name: 'Unknown',
                iconCode: 0,
                colorValue: 0,
                sortOrder: 0,
              ),
              description: tx.description,
              paymentMethod: tx.paymentMethod,
              location: tx.location,
              imagePath: tx.imagePath,
              tags: TransactionEntity.parseTagsFromString(tx.tags),
              isRecurring: tx.isRecurring,
            ),
          )
          .toList();
      return right(entities);
    } catch (e, s) {
      return left(
        DatabaseFailure('Failed to get transactions', cause: e, stackTrace: s),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> update(UpdateTransactionParams params) async {
    try {
      final affected = await _transactionDao.updateTransaction(
        TransactionsCompanion(
          id: Value(params.id),
          title: Value(params.title),
          amount: Value(params.amount),
          isExpense: Value(params.isExpense),
          date: Value(params.date),
          categoryId: Value(params.categoryId),
          description: Value(params.description),
          paymentMethod: Value(params.paymentMethod),
          location: Value(params.location),
          imagePath: Value(params.imagePath),
          tags: Value(params.tags?.join(',')),
          isRecurring: Value(params.isRecurring),
        ),
      );
      return right(affected > 0);
    } catch (e, s) {
      return left(
        DatabaseFailure(
          'Failed to update transaction',
          cause: e,
          stackTrace: s,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> add(AddTransactionParams params) async {
    try {
      final id = await _transactionDao.insertTransaction(
        TransactionsCompanion.insert(
          title: params.title,
          amount: params.amount,
          isExpense: params.isExpense,
          date: params.date,
          categoryId: params.categoryId,
          description: Value(params.description),
          paymentMethod: Value(params.paymentMethod),
          location: Value(params.location),
          imagePath: Value(params.imagePath),
          tags: Value(params.tags?.join(',')),
          isRecurring: Value(params.isRecurring),
        ),
      );
      return right(id);
    } catch (e, s) {
      return left(
        DatabaseFailure('Failed to add transaction', cause: e, stackTrace: s),
      );
    }
  }

  @override
  Future<Either<Failure, int>> delete(int id) async {
    try {
      final count = await _transactionDao.deleteTransactionById(id);
      return right(count);
    } catch (e, s) {
      return left(
        DatabaseFailure(
          'Failed to delete transaction',
          cause: e,
          stackTrace: s,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> deleteMany(List<int> ids) async {
    try {
      int total = 0;
      for (final id in ids) {
        total += await _transactionDao.deleteTransactionById(id);
      }
      return right(total);
    } catch (e, s) {
      return left(
        DatabaseFailure(
          'Failed to delete many transactions',
          cause: e,
          stackTrace: s,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> changeCategoryMany({
    required List<int> ids,
    required int categoryId,
  }) async {
    try {
      // naive update loop; could be optimized with custom query
      int affected = 0;
      for (final id in ids) {
        affected += await _transactionDao.updateTransaction(
          TransactionsCompanion(id: Value(id), categoryId: Value(categoryId)),
        );
      }
      return right(affected > 0);
    } catch (e, s) {
      return left(
        DatabaseFailure('Failed to change category', cause: e, stackTrace: s),
      );
    }
  }
}
