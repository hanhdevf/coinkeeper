import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/core/usecase/usecase.dart';
import 'package:coinkeeper/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:fpdart/fpdart.dart';

class UpdateTransactionParams {
  const UpdateTransactionParams({
    required this.id,
    required this.title,
    required this.amount,
    required this.isExpense,
    required this.date,
    required this.categoryId,
    this.description,
    this.paymentMethod,
    this.location,
    this.imagePath,
    this.tags,
    this.isRecurring = false,
  });

  final int id;
  final String title;
  final double amount;
  final bool isExpense;
  final DateTime date;
  final int categoryId;

  // Enhanced fields
  final String? description;
  final String? paymentMethod;
  final String? location;
  final String? imagePath;
  final List<String>? tags;
  final bool isRecurring;
}

class UpdateTransactionUseCase
    implements UseCase<bool, UpdateTransactionParams> {
  UpdateTransactionUseCase(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Either<Failure, bool>> call(UpdateTransactionParams params) {
    return _repository.update(params);
  }
}
