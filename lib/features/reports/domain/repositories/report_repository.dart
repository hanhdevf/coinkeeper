import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/features/reports/domain/entities/spending_item.dart';
import 'package:fpdart/fpdart.dart';

abstract class ReportRepository {
  Future<Either<Failure, List<SpendingItem>>> getSpendingByCategory({
    required DateTime from,
    required DateTime to,
    bool isExpense = true,
  });
  Future<Either<Failure, List<(DateTime month, double total)>>>
  getMonthlyTrend({
    required DateTime from,
    required DateTime to,
    bool isExpense = true,
  });
}
