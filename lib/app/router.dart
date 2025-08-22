import 'package:coinkeeper/app/scaffold_with_nav.dart';
import 'package:coinkeeper/features/categories/presentation/pages/categories_page.dart';
import 'package:coinkeeper/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:coinkeeper/features/onboarding/presentation/pages/splash_page.dart';
import 'package:coinkeeper/features/reports/domain/entities/spending_item.dart';
import 'package:coinkeeper/features/reports/presentation/pages/category_detail_page.dart';
import 'package:coinkeeper/features/reports/presentation/pages/reports_page.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:coinkeeper/features/transactions/presentation/pages/add_transaction_page.dart';
import 'package:coinkeeper/features/transactions/presentation/pages/transactions_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    // Splash screen
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (context, state) => const SplashPage(),
    ),

    // Onboarding screen
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    ShellRoute(
      builder: (BuildContext context, GoRouterState state, Widget child) {
        return ScaffoldWithNav(routes: defaultDestinations(), child: child);
      },
      routes: <RouteBase>[
        GoRoute(
          path: '/transactions',
          name: 'transactions',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: TransactionsPage()),
          routes: <RouteBase>[
            GoRoute(
              path: 'add',
              name: 'add-transaction',
              builder: (context, state) => const AddTransactionPage(),
            ),
            GoRoute(
              path: 'edit',
              name: 'edit-transaction',
              builder: (context, state) {
                final tx = state.extra as TransactionEntity?;
                return AddTransactionPage(editing: tx);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/reports',
          name: 'reports',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ReportsPage()),
          routes: <RouteBase>[
            GoRoute(
              path: 'category-detail',
              name: 'category-detail',
              builder: (context, state) {
                final extra = state.extra as Map<String, dynamic>;
                return CategoryDetailPage(
                  spendingItem: extra['spendingItem'] as SpendingItem,
                  fromDate: extra['fromDate'] as DateTime,
                  toDate: extra['toDate'] as DateTime,
                  isExpense: extra['isExpense'] as bool,
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: '/categories',
          name: 'categories',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: CategoriesPage()),
        ),
      ],
    ),
  ],
);
