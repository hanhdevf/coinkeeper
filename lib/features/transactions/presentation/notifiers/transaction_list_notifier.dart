import 'package:coinkeeper/core/database/providers.dart';
import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/core/usecase/usecase.dart';
import 'package:coinkeeper/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:coinkeeper/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:coinkeeper/features/transactions/domain/usecases/get_transactions_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

enum TransactionTypeFilter { all, income, expense }

enum TransactionSort { dateDesc, dateAsc }

class TransactionGroup {
  const TransactionGroup({required this.date, required this.items});
  final DateTime date; // start of day
  final List<TransactionEntity> items;
}

class TransactionListState {
  const TransactionListState({
    required this.loading,
    required this.error,
    required this.items,
    required this.visibleItems,
    required this.query,
    required this.type,
    required this.sort,
    required this.groups,
    required this.selectionMode,
    required this.selectedIds,
    required this.expandedDates,
  });

  factory TransactionListState.initial() => const TransactionListState(
    loading: true,
    error: None(),
    items: <TransactionEntity>[],
    visibleItems: <TransactionEntity>[],
    query: '',
    type: TransactionTypeFilter.all,
    sort: TransactionSort.dateDesc,
    groups: <TransactionGroup>[],
    selectionMode: false,
    selectedIds: <int>{},
    expandedDates: <DateTime>{},
  );

  final bool loading;
  final Option<Failure> error;
  final List<TransactionEntity> items;
  final List<TransactionEntity> visibleItems;
  final String query;
  final TransactionTypeFilter type;
  final TransactionSort sort;
  final List<TransactionGroup> groups;
  final bool selectionMode;
  final Set<int> selectedIds;
  final Set<DateTime> expandedDates;

  TransactionListState copyWith({
    bool? loading,
    Option<Failure>? error,
    List<TransactionEntity>? items,
    List<TransactionEntity>? visibleItems,
    String? query,
    TransactionTypeFilter? type,
    TransactionSort? sort,
    List<TransactionGroup>? groups,
    bool? selectionMode,
    Set<int>? selectedIds,
    Set<DateTime>? expandedDates,
  }) {
    return TransactionListState(
      loading: loading ?? this.loading,
      error: error ?? this.error,
      items: items ?? this.items,
      visibleItems: visibleItems ?? this.visibleItems,
      query: query ?? this.query,
      type: type ?? this.type,
      sort: sort ?? this.sort,
      groups: groups ?? this.groups,
      selectionMode: selectionMode ?? this.selectionMode,
      selectedIds: selectedIds ?? this.selectedIds,
      expandedDates: expandedDates ?? this.expandedDates,
    );
  }
}

final transactionRepositoryProvider = Provider((ref) {
  final dao = ref.watch(transactionDaoProvider);
  return TransactionRepositoryImpl(dao);
});

final getTransactionsUseCaseProvider = Provider((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  return GetTransactionsUseCase(repo);
});

final transactionListNotifierProvider =
    StateNotifierProvider<TransactionListNotifier, TransactionListState>((ref) {
      final useCase = ref.watch(getTransactionsUseCaseProvider);
      final repo = ref.watch(transactionRepositoryProvider);
      return TransactionListNotifier(useCase, repo)..subscribe();
    });

class TransactionListNotifier extends StateNotifier<TransactionListState> {
  TransactionListNotifier(this._getTransactions, this._repository)
    : super(TransactionListState.initial());

  final GetTransactionsUseCase _getTransactions;
  final TransactionRepository _repository;

  void subscribe() async {
    final streamEither = await _getTransactions(const NoParams());
    streamEither.match(
      (l) {
        state = state.copyWith(loading: false, error: Some(l));
      },
      (stream) async {
        await for (final either in stream) {
          either.match(
            (l) => state = state.copyWith(loading: false, error: Some(l)),
            (items) {
              final visible = _applyFilters(
                items: items,
                query: state.query,
                type: state.type,
                sort: state.sort,
              );
              final groups = _groupByDate(visible, state.sort);
              // keep expanded groups; if none set yet, default to expand all
              final Set<DateTime> newDates = groups.map((g) => g.date).toSet();
              final bool hadAny = state.expandedDates.isNotEmpty;
              final Set<DateTime> newExpanded = hadAny
                  ? state.expandedDates.intersection(newDates)
                  : newDates;
              state = state.copyWith(
                loading: false,
                error: const None(),
                items: items,
                visibleItems: visible,
                groups: groups,
                expandedDates: newExpanded,
              );
            },
          );
        }
      },
    );
  }

  Future<Option<Failure>> deleteOne(int id) async {
    final res = await _repository.delete(id);
    return res.match((l) => Some(l), (_) => const None());
  }

  Future<Option<Failure>> deleteMany(List<int> ids) async {
    final res = await _repository.deleteMany(ids);
    return res.match((l) => Some(l), (_) => const None());
  }

  void startSelection(int id) {
    final newSet = {...state.selectedIds, id};
    state = state.copyWith(selectionMode: true, selectedIds: newSet);
  }

  void toggleSelection(int id) {
    final newSet = {...state.selectedIds};
    if (newSet.contains(id)) {
      newSet.remove(id);
    } else {
      newSet.add(id);
    }
    final selectionMode = newSet.isNotEmpty;
    state = state.copyWith(selectionMode: selectionMode, selectedIds: newSet);
  }

  void clearSelection() {
    state = state.copyWith(selectionMode: false, selectedIds: <int>{});
  }

  void setQuery(String value) {
    final visible = _applyFilters(
      items: state.items,
      query: value,
      type: state.type,
      sort: state.sort,
    );
    final groups = _groupByDate(visible, state.sort);
    state = state.copyWith(query: value, visibleItems: visible, groups: groups);
  }

  void setType(TransactionTypeFilter type) {
    final visible = _applyFilters(
      items: state.items,
      query: state.query,
      type: type,
    );
    final groups = _groupByDate(visible, state.sort);
    state = state.copyWith(type: type, visibleItems: visible, groups: groups);
  }

  void setSort(TransactionSort sort) {
    final visible = _applyFilters(
      items: state.items,
      query: state.query,
      type: state.type,
      sort: sort,
    );
    final groups = _groupByDate(visible, sort);
    final Set<DateTime> newDates = groups.map((g) => g.date).toSet();
    final Set<DateTime> newExpanded = state.expandedDates.isEmpty
        ? newDates
        : state.expandedDates.intersection(newDates);
    state = state.copyWith(
      sort: sort,
      visibleItems: visible,
      groups: groups,
      expandedDates: newExpanded,
    );
  }

  List<TransactionEntity> _applyFilters({
    required List<TransactionEntity> items,
    required String query,
    required TransactionTypeFilter type,
    TransactionSort sort = TransactionSort.dateDesc,
  }) {
    Iterable<TransactionEntity> res = items;
    if (type == TransactionTypeFilter.income) {
      res = res.where((e) => !e.isExpense);
    } else if (type == TransactionTypeFilter.expense) {
      res = res.where((e) => e.isExpense);
    }
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      res = res.where(
        (e) =>
            e.title.toLowerCase().contains(q) ||
            e.category.name.toLowerCase().contains(q),
      );
    }
    final list = res.toList();
    list.sort(
      (a, b) => sort == TransactionSort.dateDesc
          ? b.date.compareTo(a.date)
          : a.date.compareTo(b.date),
    );
    return list;
  }

  List<TransactionGroup> _groupByDate(
    List<TransactionEntity> items,
    TransactionSort sort,
  ) {
    final Map<DateTime, List<TransactionEntity>> map = {};
    for (final tx in items) {
      final day = DateTime(tx.date.year, tx.date.month, tx.date.day);
      map.putIfAbsent(day, () => <TransactionEntity>[]).add(tx);
    }
    final dates = map.keys.toList()
      ..sort(
        (a, b) =>
            sort == TransactionSort.dateDesc ? b.compareTo(a) : a.compareTo(b),
      );
    return [for (final d in dates) TransactionGroup(date: d, items: map[d]!)];
  }

  void toggleGroup(DateTime date) {
    final Set<DateTime> set = {...state.expandedDates};
    if (set.contains(date)) {
      set.remove(date);
    } else {
      set.add(date);
    }
    state = state.copyWith(expandedDates: set);
  }

  void expandAll() {
    final set = state.groups.map((g) => g.date).toSet();
    state = state.copyWith(expandedDates: set);
  }

  void collapseAll() {
    state = state.copyWith(expandedDates: <DateTime>{});
  }
}
