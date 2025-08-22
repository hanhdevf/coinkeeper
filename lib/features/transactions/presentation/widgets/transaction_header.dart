import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/transactions/presentation/notifiers/transaction_list_notifier.dart';
import 'package:coinkeeper/features/transactions/presentation/widgets/enhanced_box_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TransactionHeader extends ConsumerWidget {
  const TransactionHeader({super.key, required this.state});

  final TransactionListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(transactionListNotifierProvider.notifier);
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.surface,
            theme.colorScheme.surface.withOpacity(0.8),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Selection Mode Header
            if (state.selectionMode) ...[
              _buildSelectionHeader(context, notifier),
              const SizedBox(height: 16),
            ],

            // Search Bar
            _buildSearchBar(context, notifier),
            const SizedBox(height: 16),

            // Filter Chips and Sort Button
            _buildFilterRow(context, notifier),
            const SizedBox(height: 16),

            // Action Buttons
            _buildActionButtons(context, notifier),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionHeader(
    BuildContext context,
    TransactionListNotifier notifier,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${state.selectedIds.length} giao dịch đã chọn',
              style: AppTextStyles.sectionTitle(
                context,
              ).copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ),
          EnhancedBoxIcon(
            icon: Icons.delete_outline,
            color: Colors.red,
            onPressed: state.selectedIds.isEmpty
                ? null
                : () => _showDeleteConfirmDialog(context, notifier),
            tooltip: 'Xóa đã chọn',
          ),
          const SizedBox(width: 8),
          EnhancedBoxIcon(
            icon: Icons.close,
            color: Theme.of(context).colorScheme.outline,
            onPressed: notifier.clearSelection,
            tooltip: 'Hủy chọn',
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(
    BuildContext context,
    TransactionListNotifier notifier,
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Tìm kiếm giao dịch hoặc danh mục...',
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
        ),
        onChanged: notifier.setQuery,
      ),
    );
  }

  Widget _buildFilterRow(
    BuildContext context,
    TransactionListNotifier notifier,
  ) {
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  context,
                  'Tất cả',
                  state.type == TransactionTypeFilter.all,
                  () => notifier.setType(TransactionTypeFilter.all),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  context,
                  'Thu nhập',
                  state.type == TransactionTypeFilter.income,
                  () => notifier.setType(TransactionTypeFilter.income),
                  icon: Icons.trending_up,
                  color: Colors.green,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  context,
                  'Chi tiêu',
                  state.type == TransactionTypeFilter.expense,
                  () => notifier.setType(TransactionTypeFilter.expense),
                  icon: Icons.trending_down,
                  color: Colors.red,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    bool selected,
    VoidCallback onTap, {
    IconData? icon,
    Color? color,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: selected
                    ? Colors.grey[900]
                    : color ?? Theme.of(context).colorScheme.onSurface,
              ),
              const SizedBox(width: 4),
            ],
            Text(label),
          ],
        ),
        selected: selected,
        onSelected: (_) => onTap(),
        backgroundColor: Theme.of(context).colorScheme.surface,
        selectedColor: Colors.grey[100],
        showCheckmark: false,
        labelStyle: TextStyle(
          color: selected
              ? Colors.grey[900]
              : color ?? Theme.of(context).colorScheme.onSurface,
          fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
        ),
        elevation: selected ? 4 : 1,
        pressElevation: 6,
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    TransactionListNotifier notifier,
  ) {
    return Row(
      children: [
        _buildSortButton(context, notifier),
        const SizedBox(width: 8),
        EnhancedBoxIcon(
          icon: Icons.unfold_more_rounded,
          tooltip: 'Mở rộng tất cả',
          onPressed: notifier.expandAll,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 8),
        EnhancedBoxIcon(
          icon: Icons.unfold_less_rounded,
          tooltip: 'Thu gọn tất cả',
          onPressed: notifier.collapseAll,
          color: Theme.of(context).colorScheme.primary,
        ),
        const Spacer(),
        _buildAddButton(context),
      ],
    );
  }

  Widget _buildSortButton(
    BuildContext context,
    TransactionListNotifier notifier,
  ) {
    final theme = Theme.of(context);
    final isDescending = state.sort == TransactionSort.dateDesc;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withOpacity(0.15),
            theme.colorScheme.primary.withOpacity(0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            final next = isDescending
                ? TransactionSort.dateAsc
                : TransactionSort.dateDesc;
            notifier.setSort(next);
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedRotation(
                  turns: isDescending ? 0 : 0.5,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: Icon(
                    Icons.sort_rounded,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    isDescending ? 'Mới nhất' : 'Cũ nhất',
                    key: ValueKey(isDescending),
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.pushNamed('add-transaction'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_rounded,
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thêm giao dịch',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showDeleteConfirmDialog(
    BuildContext context,
    TransactionListNotifier notifier,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => AlertDialog(
        title: const Text('Xóa giao dịch'),
        content: Text(
          'Bạn có chắc muốn xóa ${state.selectedIds.length} giao dịch đã chọn?',
        ),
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
      await notifier.deleteMany(state.selectedIds.toList());
      notifier.clearSelection();
    }
  }
}
