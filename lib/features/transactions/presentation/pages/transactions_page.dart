import 'package:coinkeeper/features/transactions/presentation/notifiers/transaction_list_notifier.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/transaction_empty_state.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/transaction_group_widget.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/transaction_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionsPage extends ConsumerWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transactionListNotifierProvider);

    if (state.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await Future<void>.delayed(const Duration(milliseconds: 300));
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: TransactionHeader(state: state)),
            if (state.groups.isEmpty)
              const SliverToBoxAdapter(child: TransactionEmptyState())
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final group = state.groups[index];
                  return TransactionGroupWidget(group: group, state: state);
                }, childCount: state.groups.length),
              ),
          ],
        ),
      ),
    );
  }
}
