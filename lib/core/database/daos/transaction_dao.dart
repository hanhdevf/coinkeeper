import 'package:coinkeeper/core/database/app_database.dart';
import 'package:coinkeeper/core/database/tables/categories_table.dart';
import 'package:coinkeeper/core/database/tables/transactions_table.dart';
import 'package:drift/drift.dart';

part 'transaction_dao.g.dart';

@DriftAccessor(tables: [Transactions, Categories])
class TransactionDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionDaoMixin {
  TransactionDao(super.db);

  Future<int> insertTransaction(TransactionsCompanion entity) =>
      into(transactions).insert(entity);

  Future<List<TransactionEntry>> getAllTransactions() =>
      select(transactions).get();

  Stream<List<TransactionEntry>> watchAllTransactions() =>
      select(transactions).watch();

  Future<int> updateTransaction(TransactionsCompanion entity) {
    final bool hasId = entity.id.present;
    if (!hasId) {
      throw ArgumentError('updateTransaction requires id to be present');
    }
    final int idValue = entity.id.value;
    final TransactionsCompanion toWrite = entity.copyWith(
      id: const Value.absent(),
    );
    return (update(
      transactions,
    )..where((tbl) => tbl.id.equals(idValue))).write(toWrite);
  }

  Future<int> deleteTransactionById(int id) =>
      (delete(transactions)..where((tbl) => tbl.id.equals(id))).go();

  Stream<List<(TransactionEntry, CategoryEntry)>>
  watchTransactionsWithCategory() {
    final query = select(transactions).join([
      innerJoin(categories, categories.id.equalsExp(transactions.categoryId)),
    ]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => (row.readTable(transactions), row.readTable(categories)),
          )
          .toList(),
    );
  }

  Future<List<(CategoryEntry, double)>> sumExpenseByCategory({
    required DateTime from,
    required DateTime to,
  }) async {
    final join =
        select(transactions).join([
            innerJoin(
              categories,
              categories.id.equalsExp(transactions.categoryId),
            ),
          ])
          ..where(transactions.isExpense.equals(true))
          ..where(transactions.date.isBetween(Variable(from), Variable(to)));

    final rows = await join.get();
    final mapped = rows
        .map((row) => (row.readTable(transactions), row.readTable(categories)))
        .toList();

    final Map<int, (CategoryEntry, double)> agg = {};
    for (final pair in mapped) {
      final tx = pair.$1;
      final cat = pair.$2;
      final prev = agg[cat.id]?.$2 ?? 0.0;
      agg[cat.id] = (cat, prev + tx.amount);
    }
    return agg.values.toList();
  }

  Future<List<(CategoryEntry, double)>> sumByCategory({
    required DateTime from,
    required DateTime to,
    required bool isExpense,
  }) async {
    final join =
        select(transactions).join([
            innerJoin(
              categories,
              categories.id.equalsExp(transactions.categoryId),
            ),
          ])
          ..where(transactions.isExpense.equals(isExpense))
          ..where(transactions.date.isBetween(Variable(from), Variable(to)));

    final rows = await join.get();
    final mapped = rows
        .map((row) => (row.readTable(transactions), row.readTable(categories)))
        .toList();

    final Map<int, (CategoryEntry, double)> agg = {};
    for (final pair in mapped) {
      final tx = pair.$1;
      final cat = pair.$2;
      final prev = agg[cat.id]?.$2 ?? 0.0;
      agg[cat.id] = (cat, prev + tx.amount);
    }
    return agg.values.toList();
  }

  Future<List<(DateTime month, double total)>> getMonthlyTrend({
    required DateTime from,
    required DateTime to,
    bool isExpense = true,
  }) async {
    final query = select(transactions)
      ..where((tbl) => tbl.isExpense.equals(isExpense))
      ..where((tbl) => tbl.date.isBetween(Variable(from), Variable(to)))
      ..orderBy([(tbl) => OrderingTerm.asc(tbl.date)]);

    final rows = await query.get();

    final Map<String, double> monthlyTotals = {};

    for (final tx in rows) {
      final monthKey = '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}';
      monthlyTotals[monthKey] = (monthlyTotals[monthKey] ?? 0.0) + tx.amount;
    }

    return monthlyTotals.entries
        .map((entry) {
          final parts = entry.key.split('-');
          final year = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          return (DateTime(year, month), entry.value);
        })
        .toList()
      ..sort((a, b) => a.$1.compareTo(b.$1));
  }

  Future<List<TransactionEntry>> getTransactionsByCategory({
    required int categoryId,
    required DateTime fromDate,
    required DateTime toDate,
    required bool isExpense,
  }) async {
    final query = select(transactions)
      ..where((tbl) => tbl.categoryId.equals(categoryId))
      ..where((tbl) => tbl.isExpense.equals(isExpense))
      ..where((tbl) => tbl.date.isBetween(Variable(fromDate), Variable(toDate)))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.date)]);

    return await query.get();
  }
}
