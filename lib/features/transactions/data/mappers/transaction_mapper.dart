import 'package:coinkeeper/core/database/app_database.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';

extension TransactionRowMapper on (TransactionEntry, CategoryEntry) {
  TransactionEntity toEntity() {
    final (tx, cat) = this;
    return TransactionEntity(
      id: tx.id,
      title: tx.title,
      amount: tx.amount,
      isExpense: tx.isExpense,
      date: tx.date,
      category: CategoryEntity(
        id: cat.id,
        name: cat.name,
        iconCode: cat.iconCode,
        colorValue: cat.colorValue,
        sortOrder: cat.sortOrder,
      ),
      description: tx.description,
      paymentMethod: tx.paymentMethod,
      location: tx.location,
      imagePath: tx.imagePath,
      tags: TransactionEntity.parseTagsFromString(tx.tags),
      isRecurring: tx.isRecurring,
    );
  }
}
