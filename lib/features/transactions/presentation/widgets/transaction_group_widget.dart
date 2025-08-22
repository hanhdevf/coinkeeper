import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/transactions/presentation/notifiers/transaction_list_notifier.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/transaction_detail_helper.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/transaction_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class TransactionGroupWidget extends ConsumerWidget {
  const TransactionGroupWidget({
    super.key,
    required this.group,
    required this.state,
  });

  final TransactionGroup group;
  final TransactionListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(transactionListNotifierProvider.notifier);
    final theme = Theme.of(context);
    final isExpanded = state.expandedDates.contains(group.date);

    // Calculate total for this group
    final totalIncome = group.items
        .where((item) => !item.isExpense)
        .fold(0.0, (sum, item) => sum + item.amount);
    final totalExpense = group.items
        .where((item) => item.isExpense)
        .fold(0.0, (sum, item) => sum + item.amount);
    final netAmount = totalIncome - totalExpense;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _buildGroupHeader(context, notifier, isExpanded, netAmount),
          if (isExpanded) _buildTransactionList(context, notifier),
        ],
      ),
    );
  }

  Widget _buildGroupHeader(
    BuildContext context,
    TransactionListNotifier notifier,
    bool isExpanded,
    double netAmount,
  ) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
      decimalDigits: 0,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => notifier.toggleGroup(group.date),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primaryContainer.withOpacity(0.3),
                theme.colorScheme.secondaryContainer.withOpacity(0.2),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // Date info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatDateHeader(group.date),
                          style: AppTextStyles.sectionTitle(context).copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${group.items.length} giao dịch',
                          style: AppTextStyles.caption(context).copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Net amount - fixed width for alignment
                  SizedBox(
                    width: 120,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          netAmount >= 0
                              ? '+${currencyFormat.format(netAmount)}'
                              : currencyFormat.format(netAmount),
                          style: AppTextStyles.sectionTitle(context).copyWith(
                            color: netAmount >= 0 ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          netAmount >= 0 ? 'Thặng dư' : 'Thâm hụt',
                          style: AppTextStyles.caption(context).copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Expand/Collapse icon - back to right with fixed position
                  SizedBox(
                    width: 44,
                    child: AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.expand_more_rounded,
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Summary row when collapsed
              if (!isExpanded && group.items.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildSummaryRow(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
      decimalDigits: 0,
    );

    final totalIncome = group.items
        .where((item) => !item.isExpense)
        .fold(0.0, (sum, item) => sum + item.amount);
    final totalExpense = group.items
        .where((item) => item.isExpense)
        .fold(0.0, (sum, item) => sum + item.amount);

    return Row(
      children: [
        // Income
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.trending_up_rounded,
                  color: Colors.green,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    currencyFormat.format(totalIncome),
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 8),

        // Expense
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.trending_down_rounded,
                  color: Colors.red,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    currencyFormat.format(totalExpense),
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionList(
    BuildContext context,
    TransactionListNotifier notifier,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Column(
        children: [
          const Divider(height: 1),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: group.items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final item = group.items[index];
              return TransactionItemWidget(
                item: item,
                state: state,
                animationIndex: index,
                onLongPress: () => notifier.startSelection(item.id),
                onTap: () {
                  if (state.selectionMode) {
                    notifier.toggleSelection(item.id);
                  } else {
                    // Show transaction detail modal
                    TransactionDetailHelper.showTransactionDetail(context, item);
                  }
                },
                onEdit: () => _navigateToEdit(context, item),
                onDelete: () => _showDeleteDialog(context, notifier, item),
              );
            },
          ),
        ],
      ),
    );
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Hôm nay';
    } else if (dateOnly == yesterday) {
      return 'Hôm qua';
    } else {
      final df = DateFormat('dd/MM/yyyy');
      return df.format(date);
    }
  }

  void _navigateToEdit(BuildContext context, item) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        context.pushNamed('edit-transaction', extra: item);
      }
    });
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    TransactionListNotifier notifier,
    item,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => AlertDialog(
        title: const Text('Xóa giao dịch'),
        content: const Text('Bạn có chắc muốn xóa giao dịch này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await notifier.deleteOne(item.id);
      });
    }
  }
}
