import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/transaction_detail_modal.dart';
import 'package:flutter/material.dart';

/// Helper class for showing transaction detail modal
class TransactionDetailHelper {
  /// Shows transaction detail modal as a bottom sheet
  static Future<void> showTransactionDetail(
    BuildContext context,
    TransactionEntity transaction,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      showDragHandle: false,
      builder: (context) => TransactionDetailModal(transaction: transaction),
    );
  }

  /// Shows transaction detail as a full page (alternative approach)
  static Future<void> showTransactionDetailPage(
    BuildContext context,
    TransactionEntity transaction,
  ) async {
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => 
            Scaffold(
              body: TransactionDetailModal(transaction: transaction),
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;

          final tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  /// Shows transaction detail with hero animation (for future use)
  static Future<void> showTransactionDetailWithHero(
    BuildContext context,
    TransactionEntity transaction, {
    required String heroTag,
  }) async {
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => 
            Hero(
              tag: heroTag,
              child: Scaffold(
                body: TransactionDetailModal(transaction: transaction),
              ),
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }
}
