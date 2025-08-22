import 'package:coinkeeper/core/database/providers.dart';
import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:coinkeeper/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:coinkeeper/features/transactions/domain/usecases/add_transaction_usecase.dart';
import 'package:coinkeeper/features/transactions/domain/usecases/update_transaction_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

class AddTransactionState {
  const AddTransactionState({
    required this.submitting,
    required this.success,
    required this.error,
  });

  factory AddTransactionState.initial() => const AddTransactionState(
    submitting: false,
    success: false,
    error: None(),
  );

  final bool submitting;
  final bool success;
  final Option<Failure> error;

  AddTransactionState copyWith({
    bool? submitting,
    bool? success,
    Option<Failure>? error,
  }) {
    return AddTransactionState(
      submitting: submitting ?? this.submitting,
      success: success ?? this.success,
      error: error ?? this.error,
    );
  }
}

final addTransactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final dao = ref.watch(transactionDaoProvider);
  return TransactionRepositoryImpl(dao);
});

final addTransactionUseCaseProvider = Provider<AddTransactionUseCase>((ref) {
  final repo = ref.watch(addTransactionRepositoryProvider);
  return AddTransactionUseCase(repo);
});

final updateTransactionUseCaseProvider = Provider<UpdateTransactionUseCase>((
  ref,
) {
  final repo = ref.watch(addTransactionRepositoryProvider);
  return UpdateTransactionUseCase(repo);
});

final addTransactionNotifierProvider =
    StateNotifierProvider<AddTransactionNotifier, AddTransactionState>((ref) {
      final addUseCase = ref.watch(addTransactionUseCaseProvider);
      final updateUseCase = ref.watch(updateTransactionUseCaseProvider);
      return AddTransactionNotifier(addUseCase, updateUseCase);
    });

class AddTransactionNotifier extends StateNotifier<AddTransactionState> {
  AddTransactionNotifier(this._addTransaction, this._updateTransaction)
    : super(AddTransactionState.initial());

  final AddTransactionUseCase _addTransaction;
  final UpdateTransactionUseCase _updateTransaction;

  Future<void> submit(AddTransactionParams params) async {
    state = state.copyWith(
      submitting: true,
      success: false,
      error: const None(),
    );
    final result = await _addTransaction(params);
    result.match(
      (l) => state = state.copyWith(submitting: false, error: Some(l)),
      (_) => state = state.copyWith(submitting: false, success: true),
    );
  }

  Future<void> update(UpdateTransactionParams params) async {
    state = state.copyWith(
      submitting: true,
      success: false,
      error: const None(),
    );
    final result = await _updateTransaction(params);
    result.match(
      (l) => state = state.copyWith(submitting: false, error: Some(l)),
      (_) => state = state.copyWith(submitting: false, success: true),
    );
  }

  void resetState() {
    state = AddTransactionState.initial();
  }
}
