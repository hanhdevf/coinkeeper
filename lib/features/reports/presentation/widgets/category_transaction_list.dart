import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/reports/presentation/notifiers/category_detail_notifier.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/transaction_detail_helper.dart';

class CategoryTransactionList extends ConsumerStatefulWidget {
  const CategoryTransactionList({super.key});

  @override
  ConsumerState<CategoryTransactionList> createState() => _CategoryTransactionListState();
}

class _CategoryTransactionListState extends ConsumerState<CategoryTransactionList>
    with TickerProviderStateMixin {
  late AnimationController _listController;
  late Animation<double> _listAnimation;

  @override
  void initState() {
    super.initState();

    _listController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _listAnimation = CurvedAnimation(
      parent: _listController,
      curve: Curves.easeOutCubic,
    );

    // Start animation with delay
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _listController.forward();
    });
  }

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(categoryDetailNotifierProvider);
    final notifier = ref.read(categoryDetailNotifierProvider.notifier);
    final theme = Theme.of(context);

    if (state.loading) {
      return _buildLoadingState(theme);
    }

    final transactions = state.filteredAndSortedTransactions;
    final category = state.category;

    if (category == null) {
      return const SizedBox.shrink();
    }

    final color = category.colorValue != 0
        ? Color(category.colorValue)
        : theme.colorScheme.primary;

    return FadeTransition(
      opacity: _listAnimation,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.surface,
              theme.colorScheme.surface.withValues(alpha: 0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with filters
            _buildHeader(context, theme, color, notifier, transactions.length),

            const SizedBox(height: 20),

            // Transaction List
            if (transactions.isEmpty)
              _buildEmptyState(theme)
            else
              ...transactions.asMap().entries.map((entry) {
                final index = entry.key;
                final transaction = entry.value;
                return _buildTransactionItem(
                  context,
                  theme,
                  color,
                  transaction,
                  index,
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ThemeData theme,
    Color color,
    CategoryDetailNotifier notifier,
    int transactionCount,
  ) {
    final state = ref.watch(categoryDetailNotifierProvider);

    return Column(
      children: [
        // Title Row
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.list_alt_rounded,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Danh sách giao dịch',
                style: AppTextStyles.sectionTitle(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$transactionCount giao dịch',
                style: AppTextStyles.caption(context).copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Filter and Sort Row
        Row(
          children: [
            // Sort Button
            _buildSortButton(context, theme, color, notifier, state),
            const SizedBox(width: 8),
            // Filter Button
            _buildFilterButton(context, theme, color, notifier, state),
            const Spacer(),
            // Clear Filters
            if (state.filterByAmount || state.sortBy != CategoryDetailSortBy.date)
              TextButton.icon(
                onPressed: notifier.clearFilters,
                icon: Icon(Icons.clear_rounded, size: 16, color: theme.colorScheme.error),
                label: Text(
                  'Xóa bộ lọc',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildSortButton(
    BuildContext context,
    ThemeData theme,
    Color color,
    CategoryDetailNotifier notifier,
    CategoryDetailState state,
  ) {
    String getSortText() {
      switch (state.sortBy) {
        case CategoryDetailSortBy.date:
          return state.sortAscending ? 'Cũ nhất' : 'Mới nhất';
        case CategoryDetailSortBy.amount:
          return state.sortAscending ? 'Thấp nhất' : 'Cao nhất';
        case CategoryDetailSortBy.description:
          return state.sortAscending ? 'A-Z' : 'Z-A';
      }
    }

    return PopupMenuButton<CategoryDetailSortBy>(
      onSelected: notifier.setSortBy,
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: CategoryDetailSortBy.date,
          child: Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 16),
              SizedBox(width: 8),
              Text('Theo ngày'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: CategoryDetailSortBy.amount,
          child: Row(
            children: [
              Icon(Icons.attach_money_rounded, size: 16),
              SizedBox(width: 8),
              Text('Theo số tiền'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: CategoryDetailSortBy.description,
          child: Row(
            children: [
              Icon(Icons.text_fields_rounded, size: 16),
              SizedBox(width: 8),
              Text('Theo mô tả'),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sort_rounded, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              getSortText(),
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(
    BuildContext context,
    ThemeData theme,
    Color color,
    CategoryDetailNotifier notifier,
    CategoryDetailState state,
  ) {
    return IconButton(
      onPressed: () => _showFilterDialog(context, notifier, state),
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: state.filterByAmount 
              ? color.withValues(alpha: 0.2)
              : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: state.filterByAmount 
                ? color
                : color.withValues(alpha: 0.3),
          ),
        ),
        child: Icon(
          Icons.filter_list_rounded,
          size: 16,
          color: color,
        ),
      ),
    );
  }

  Widget _buildTransactionItem(
    BuildContext context,
    ThemeData theme,
    Color color,
    TransactionEntity transaction,
    int index,
  ) {
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
      decimalDigits: 0,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (index * 50)),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 20),
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: GestureDetector(
              onTap: () => TransactionDetailHelper.showTransactionDetail(context, transaction),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.shadow.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              child: Row(
                children: [
                  // Date
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${transaction.date.day}',
                          style: AppTextStyles.caption(context).copyWith(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Th${transaction.date.month}',
                          style: AppTextStyles.caption(context).copyWith(
                            color: color.withValues(alpha: 0.7),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Transaction Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.title,
                          style: AppTextStyles.body(context).copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat('HH:mm').format(transaction.date),
                          style: AppTextStyles.caption(context),
                        ),
                      ],
                    ),
                  ),

                  // Amount
                  Text(
                    currencyFormat.format(transaction.amount),
                    style: AppTextStyles.body(context).copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ));
      },
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return SizedBox(
      height: 120,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_rounded,
              size: 32,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 8),
            Text(
              'Không có giao dịch nào',
              style: AppTextStyles.body(context).copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
        ),
      ),
    );
  }

  void _showFilterDialog(
    BuildContext context,
    CategoryDetailNotifier notifier,
    CategoryDetailState state,
  ) {
    // TODO: Implement filter dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tính năng lọc sẽ được thêm sau')),
    );
  }
}
