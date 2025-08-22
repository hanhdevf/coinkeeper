import 'package:coinkeeper/core/database/daos/transaction_dao.dart';
import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/reports/domain/entities/spending_item.dart';
import 'package:coinkeeper/features/reports/domain/repositories/report_repository.dart';
import 'package:fpdart/fpdart.dart';

class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this._txDao);

  final TransactionDao _txDao;

  @override
  Future<Either<Failure, List<SpendingItem>>> getSpendingByCategory({
    required DateTime from,
    required DateTime to,
    bool isExpense = true,
  }) async {
    try {
      final rows = await _txDao.sumByCategory(
        from: from,
        to: to,
        isExpense: isExpense,
      );
      final result =
          rows
              .map(
                (e) => SpendingItem(
                  category: CategoryEntity(
                    id: e.$1.id,
                    name: e.$1.name,
                    iconCode: e.$1.iconCode,
                    colorValue: e.$1.colorValue,
                    sortOrder: e.$1.sortOrder,
                  ),
                  total: e.$2,
                ),
              )
              .toList()
            ..sort((a, b) => b.total.compareTo(a.total));
      return right(result);
    } catch (e, s) {
      return left(
        DatabaseFailure('Failed to compute report', cause: e, stackTrace: s),
      );
    }
  }

  @override
  Future<Either<Failure, List<(DateTime month, double total)>>> getMonthlyTrend({
    required DateTime from,
    required DateTime to,
    bool isExpense = true,
  }) async {
    try {
      final rows = await _txDao.getMonthlyTrend(
        from: from,
        to: to,
        isExpense: isExpense,
      );
      return right(rows);
    } catch (e, s) {
      return left(
        DatabaseFailure('Failed to get monthly trend', cause: e, stackTrace: s),
      );
    }
  }
}
