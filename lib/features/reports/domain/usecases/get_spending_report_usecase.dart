import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/core/usecase/usecase.dart';
import 'package:coinkeeper/features/reports/domain/entities/spending_item.dart';
import 'package:coinkeeper/features/reports/domain/repositories/report_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetSpendingReportParams {
  const GetSpendingReportParams({
    required this.from,
    required this.to,
    this.isExpense = true,
  });
  final DateTime from;
  final DateTime to;
  final bool isExpense;
}

class GetSpendingReportUseCase
    implements UseCase<List<SpendingItem>, GetSpendingReportParams> {
  GetSpendingReportUseCase(this._repo);

  final ReportRepository _repo;

  @override
  Future<Either<Failure, List<SpendingItem>>> call(
    GetSpendingReportParams params,
  ) {
    return _repo.getSpendingByCategory(
      from: params.from,
      to: params.to,
      isExpense: params.isExpense,
    );
  }
}
