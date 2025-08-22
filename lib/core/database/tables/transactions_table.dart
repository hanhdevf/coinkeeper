import 'package:coinkeeper/core/database/tables/categories_table.dart';
import 'package:drift/drift.dart';

@DataClassName('TransactionEntry')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  RealColumn get amount => real()();
  BoolColumn get isExpense => boolean()();
  DateTimeColumn get date => dateTime()();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.cascade)();

  // New fields for enhanced transaction details
  TextColumn get description => text().nullable()();
  TextColumn get paymentMethod => text().nullable()();
  TextColumn get location => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  TextColumn get tags => text().nullable()(); // JSON string for multiple tags
  BoolColumn get isRecurring => boolean().withDefault(const Constant(false))();
}
