import 'package:coinkeeper/core/database/daos/transaction_dao.dart';
import 'package:coinkeeper/core/database/providers.dart';
import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/features/categories/presentation/notifiers/category_notifier.dart';
import 'package:coinkeeper/features/transactions/presentation/notifiers/add_transaction_notifier.dart';
import 'package:coinkeeper/features/transactions/presentation/notifiers/transaction_list_notifier.dart';
import 'package:coinkeeper/features/reports/data/repositories/report_repository_impl.dart';
import 'package:coinkeeper/features/reports/domain/entities/spending_item.dart';
import 'package:coinkeeper/features/reports/domain/repositories/report_repository.dart';
import 'package:coinkeeper/features/reports/domain/usecases/get_spending_report_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

class ReportState {
  const ReportState({
    required this.loading,
    required this.items,
    required this.error,
    required this.from,
    required this.to,
    required this.isExpense,
  });

  factory ReportState.initial() {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, 1);
    final to = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
    return ReportState(
      loading: true,
      items: const <SpendingItem>[],
      error: const None(),
      from: from,
      to: to,
      isExpense: true,
    );
  }

  final bool loading;
  final List<SpendingItem> items;
  final Option<Failure> error;
  final DateTime from;
  final DateTime to;
  final bool isExpense;

  ReportState copyWith({
    bool? loading,
    List<SpendingItem>? items,
    Option<Failure>? error,
    DateTime? from,
    DateTime? to,
    bool? isExpense,
  }) {
    return ReportState(
      loading: loading ?? this.loading,
      items: items ?? this.items,
      error: error ?? this.error,
      from: from ?? this.from,
      to: to ?? this.to,
      isExpense: isExpense ?? this.isExpense,
    );
  }
}

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final TransactionDao dao = ref.watch(transactionDaoProvider);
  return ReportRepositoryImpl(dao);
});

final getSpendingReportUseCaseProvider = Provider<GetSpendingReportUseCase>((
  ref,
) {
  final repo = ref.watch(reportRepositoryProvider);
  return GetSpendingReportUseCase(repo);
});

final reportNotifierProvider =
    StateNotifierProvider<ReportNotifier, ReportState>((ref) {
      final useCase = ref.watch(getSpendingReportUseCaseProvider);
      final notifier = ReportNotifier(useCase, ref);
      notifier.loadCurrentMonth();
      return notifier;
    });

// Provider to watch category changes and trigger report reload
final categoryWatcherProvider = Provider<void>((ref) {
  // Watch category changes
  ref.listen(categoryNotifierProvider, (previous, next) {
    // Only reload if categories actually changed (not just loading state)
    if (previous != null &&
        !previous.loading &&
        !next.loading &&
        previous.items != next.items) {
      // Trigger report reload
      Future.microtask(() {
        ref.read(reportNotifierProvider.notifier).reloadCurrentData();
      });
    }
  });
});

class ReportNotifier extends StateNotifier<ReportState> {
  ReportNotifier(this._getReport, this._ref) : super(ReportState.initial()) {
    _setupListeners();
  }

  final GetSpendingReportUseCase _getReport;
  final Ref _ref;

  void _setupListeners() {
    // Listen to transaction add/update changes
    _ref.listen(addTransactionNotifierProvider, (previous, next) {
      // If a transaction was successfully added or updated, reload reports
      if (previous != null &&
          !previous.success &&
          next.success) {
        Future.microtask(() {
          reloadCurrentData();
        });
      }
    });

    // Listen to transaction list changes (for deletions and other updates)
    _ref.listen(transactionListNotifierProvider, (previous, next) {
      // If transaction list changed (items count different), reload reports
      if (previous != null &&
          !previous.loading &&
          !next.loading &&
          previous.items.length != next.items.length) {
        Future.microtask(() {
          reloadCurrentData();
        });
      }
    });
  }

  Future<void> loadCurrentMonth() async {
    state = state.copyWith(loading: true, error: const None());
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, 1);
    final to = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
    final res = await _getReport(
      GetSpendingReportParams(from: from, to: to, isExpense: state.isExpense),
    );
    res.match(
      (l) => state = state.copyWith(
        loading: false,
        error: Some(l),
        from: from,
        to: to,
      ),
      (items) => state = state.copyWith(
        loading: false,
        items: items,
        from: from,
        to: to,
      ),
    );
  }

  Future<void> loadRange(DateTime from, DateTime to) async {
    state = state.copyWith(loading: true, error: const None());
    final res = await _getReport(
      GetSpendingReportParams(from: from, to: to, isExpense: state.isExpense),
    );
    res.match(
      (l) => state = state.copyWith(
        loading: false,
        error: Some(l),
        from: from,
        to: to,
      ),
      (items) => state = state.copyWith(
        loading: false,
        items: items,
        from: from,
        to: to,
      ),
    );
  }

  void setReportType(bool isExpense) {
    state = state.copyWith(isExpense: isExpense);
    // reload current range
    loadRange(state.from, state.to);
  }

  Future<void> reloadCurrentData() async {
    // Reload with current date range and expense type
    await loadRange(state.from, state.to);
  }
}
