import 'package:coinkeeper/core/database/daos/transaction_dao.dart';
import 'package:coinkeeper/core/database/providers.dart';
import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

class CategoryDetailState {
  const CategoryDetailState({
    required this.loading,
    required this.transactions,
    required this.error,
    required this.category,
    required this.fromDate,
    required this.toDate,
    required this.isExpense,
    required this.sortBy,
    required this.sortAscending,
    required this.filterByAmount,
    required this.minAmount,
    required this.maxAmount,
  });

  factory CategoryDetailState.initial() {
    return const CategoryDetailState(
      loading: false,
      transactions: <TransactionEntity>[],
      error: None(),
      category: null,
      fromDate: null,
      toDate: null,
      isExpense: true,
      sortBy: CategoryDetailSortBy.date,
      sortAscending: false,
      filterByAmount: false,
      minAmount: 0,
      maxAmount: 0,
    );
  }

  final bool loading;
  final List<TransactionEntity> transactions;
  final Option<Failure> error;
  final CategoryEntity? category;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool isExpense;
  final CategoryDetailSortBy sortBy;
  final bool sortAscending;
  final bool filterByAmount;
  final double minAmount;
  final double maxAmount;

  CategoryDetailState copyWith({
    bool? loading,
    List<TransactionEntity>? transactions,
    Option<Failure>? error,
    CategoryEntity? category,
    DateTime? fromDate,
    DateTime? toDate,
    bool? isExpense,
    CategoryDetailSortBy? sortBy,
    bool? sortAscending,
    bool? filterByAmount,
    double? minAmount,
    double? maxAmount,
  }) {
    return CategoryDetailState(
      loading: loading ?? this.loading,
      transactions: transactions ?? this.transactions,
      error: error ?? this.error,
      category: category ?? this.category,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      isExpense: isExpense ?? this.isExpense,
      sortBy: sortBy ?? this.sortBy,
      sortAscending: sortAscending ?? this.sortAscending,
      filterByAmount: filterByAmount ?? this.filterByAmount,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
    );
  }

  // Computed properties
  double get totalAmount => transactions.fold(0.0, (sum, t) => sum + t.amount);
  
  int get transactionCount => transactions.length;
  
  double get averageAmount => transactionCount > 0 ? totalAmount / transactionCount : 0;
  
  double get averagePerDay {
    if (fromDate == null || toDate == null || transactionCount == 0) return 0;
    final days = toDate!.difference(fromDate!).inDays + 1;
    return totalAmount / days;
  }

  List<TransactionEntity> get filteredAndSortedTransactions {
    final filtered = transactions.where((t) {
      if (filterByAmount) {
        return t.amount >= minAmount && t.amount <= maxAmount;
      }
      return true;
    }).toList();

    // Sort transactions
    filtered.sort((a, b) {
      int comparison;
      switch (sortBy) {
        case CategoryDetailSortBy.date:
          comparison = a.date.compareTo(b.date);
          break;
        case CategoryDetailSortBy.amount:
          comparison = a.amount.compareTo(b.amount);
          break;
        case CategoryDetailSortBy.description:
          comparison = a.title.compareTo(b.title);
          break;
      }
      return sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  // Group transactions by date for trend chart
  Map<DateTime, double> get dailyTotals {
    final Map<DateTime, double> dailyMap = {};
    
    for (final transaction in transactions) {
      final date = DateTime(
        transaction.date.year,
        transaction.date.month,
        transaction.date.day,
      );
      dailyMap[date] = (dailyMap[date] ?? 0) + transaction.amount;
    }
    
    return dailyMap;
  }
}

enum CategoryDetailSortBy { date, amount, description }

final categoryDetailNotifierProvider =
    StateNotifierProvider<CategoryDetailNotifier, CategoryDetailState>((ref) {
  final dao = ref.watch(transactionDaoProvider);
  return CategoryDetailNotifier(dao);
});

class CategoryDetailNotifier extends StateNotifier<CategoryDetailState> {
  CategoryDetailNotifier(this._transactionDao) : super(CategoryDetailState.initial());

  final TransactionDao _transactionDao;

  Future<void> loadCategoryDetails(
    CategoryEntity category,
    DateTime fromDate,
    DateTime toDate,
    bool isExpense,
  ) async {
    state = state.copyWith(
      loading: true,
      error: const None(),
      category: category,
      fromDate: fromDate,
      toDate: toDate,
      isExpense: isExpense,
    );

    try {
      final transactionEntries = await _transactionDao.getTransactionsByCategory(
        categoryId: category.id,
        fromDate: fromDate,
        toDate: toDate,
        isExpense: isExpense,
      );

      // Convert TransactionEntry to TransactionEntity
      final transactions = transactionEntries.map((entry) => TransactionEntity(
        id: entry.id,
        title: entry.title,
        amount: entry.amount,
        isExpense: entry.isExpense,
        date: entry.date,
        category: category,
      )).toList();

      state = state.copyWith(
        loading: false,
        transactions: transactions,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: Some(DatabaseFailure(e.toString())),
      );
    }
  }

  void setSortBy(CategoryDetailSortBy sortBy) {
    if (state.sortBy == sortBy) {
      // Toggle sort direction if same sort type
      state = state.copyWith(sortAscending: !state.sortAscending);
    } else {
      // Set new sort type with default direction
      state = state.copyWith(
        sortBy: sortBy,
        sortAscending: sortBy == CategoryDetailSortBy.date ? false : true,
      );
    }
  }

  void setAmountFilter(bool enabled, {double? minAmount, double? maxAmount}) {
    state = state.copyWith(
      filterByAmount: enabled,
      minAmount: minAmount ?? state.minAmount,
      maxAmount: maxAmount ?? state.maxAmount,
    );
  }

  void clearFilters() {
    state = state.copyWith(
      filterByAmount: false,
      minAmount: 0,
      maxAmount: 0,
      sortBy: CategoryDetailSortBy.date,
      sortAscending: false,
    );
  }

  Future<void> refresh() async {
    if (state.category != null && 
        state.fromDate != null && 
        state.toDate != null) {
      await loadCategoryDetails(
        state.category!,
        state.fromDate!,
        state.toDate!,
        state.isExpense,
      );
    }
  }
}
