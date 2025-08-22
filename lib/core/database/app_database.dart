import 'dart:io';

import 'package:coinkeeper/core/database/daos/category_dao.dart';
import 'package:coinkeeper/core/database/daos/transaction_dao.dart';
import 'package:coinkeeper/core/database/tables/categories_table.dart';
import 'package:coinkeeper/core/database/tables/transactions_table.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Categories, Transactions],
  daos: [CategoryDao, TransactionDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      // Seed default categories
      final int foodId = await into(categories).insert(
        CategoriesCompanion.insert(name: 'Ăn uống', sortOrder: const Value(0)),
      );
      final int transportId = await into(categories).insert(
        CategoriesCompanion.insert(name: 'Đi lại', sortOrder: const Value(1)),
      );
      final int entertainmentId = await into(categories).insert(
        CategoriesCompanion.insert(name: 'Giải trí', sortOrder: const Value(2)),
      );
      final int salaryId = await into(categories).insert(
        CategoriesCompanion.insert(name: 'Lương', sortOrder: const Value(3)),
      );

      // Seed sample transactions
      final DateTime now = DateTime.now();
      await into(transactions).insert(
        TransactionsCompanion.insert(
          title: 'Bữa trưa',
          amount: 80.0,
          isExpense: true,
          date: now,
          categoryId: foodId,
        ),
      );
      await into(transactions).insert(
        TransactionsCompanion.insert(
          title: 'Taxi',
          amount: 120.0,
          isExpense: true,
          date: now.subtract(const Duration(days: 1)),
          categoryId: transportId,
        ),
      );
      await into(transactions).insert(
        TransactionsCompanion.insert(
          title: 'Xem phim',
          amount: 150.0,
          isExpense: true,
          date: now.subtract(const Duration(days: 2)),
          categoryId: entertainmentId,
        ),
      );
      await into(transactions).insert(
        TransactionsCompanion.insert(
          title: 'Lương tháng',
          amount: 15000.0,
          isExpense: false,
          date: DateTime(now.year, now.month, 1),
          categoryId: salaryId,
        ),
      );
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Add migration steps when schemaVersion increases
      if (from < 2) {
        await m.addColumn(categories, categories.iconCode);
        await m.addColumn(categories, categories.colorValue);
        await m.addColumn(categories, categories.sortOrder);
        // Set initial sort order based on id so current order is stable
        await customStatement('UPDATE categories SET sort_order = id');
      }

      if (from < 3) {
        // Migration for enhanced transaction fields
        await m.addColumn(transactions, transactions.description);
        await m.addColumn(transactions, transactions.paymentMethod);
        await m.addColumn(transactions, transactions.location);
        await m.addColumn(transactions, transactions.imagePath);
        await m.addColumn(transactions, transactions.tags);
        await m.addColumn(transactions, transactions.isRecurring);

        // Set default payment method for existing transactions
        await customStatement(
          "UPDATE transactions SET payment_method = 'Tiền mặt' WHERE payment_method IS NULL"
        );
      }
    },
    beforeOpen: (details) async {
      // If database already existed and is empty, seed baseline data once
      final existingTx = await select(transactions).get();
      if (existingTx.isEmpty) {
        // Ensure categories exist
        final existingCats = await select(categories).get();
        int? foodId;
        int? transportId;
        int? entertainmentId;
        int? salaryId;

        if (existingCats.isEmpty) {
          foodId = await into(
            categories,
          ).insert(CategoriesCompanion.insert(name: 'Ăn uống'));
          transportId = await into(
            categories,
          ).insert(CategoriesCompanion.insert(name: 'Đi lại'));
          entertainmentId = await into(
            categories,
          ).insert(CategoriesCompanion.insert(name: 'Giải trí'));
          salaryId = await into(
            categories,
          ).insert(CategoriesCompanion.insert(name: 'Lương'));
        } else {
          foodId = existingCats
              .firstWhere(
                (c) => c.name == 'Ăn uống',
                orElse: () => existingCats.first,
              )
              .id;
          transportId = existingCats
              .firstWhere(
                (c) => c.name == 'Đi lại',
                orElse: () => existingCats.first,
              )
              .id;
          entertainmentId = existingCats
              .firstWhere(
                (c) => c.name == 'Giải trí',
                orElse: () => existingCats.first,
              )
              .id;
          salaryId = existingCats
              .firstWhere(
                (c) => c.name == 'Lương',
                orElse: () => existingCats.first,
              )
              .id;
        }

        final DateTime now = DateTime.now();
        await into(transactions).insert(
          TransactionsCompanion.insert(
            title: 'Bữa trưa',
            amount: 80.0,
            isExpense: true,
            date: now,
            categoryId: foodId,
          ),
        );
        await into(transactions).insert(
          TransactionsCompanion.insert(
            title: 'Taxi',
            amount: 120.0,
            isExpense: true,
            date: now.subtract(const Duration(days: 1)),
            categoryId: transportId,
          ),
        );
        await into(transactions).insert(
          TransactionsCompanion.insert(
            title: 'Xem phim',
            amount: 150.0,
            isExpense: true,
            date: now.subtract(const Duration(days: 2)),
            categoryId: entertainmentId,
          ),
        );
        await into(transactions).insert(
          TransactionsCompanion.insert(
            title: 'Lương tháng',
            amount: 15000.0,
            isExpense: false,
            date: DateTime(now.year, now.month, 1),
            categoryId: salaryId,
          ),
        );
      }
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/coinkeeper.sqlite');
    return NativeDatabase.createInBackground(file);
  });
}

// DAOs moved to separate files under daos/
