import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:coinkeeper/features/transactions/presentation/notifiers/transaction_list_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class TransactionItemWidget extends ConsumerStatefulWidget {
  const TransactionItemWidget({
    super.key,
    required this.item,
    required this.state,
    required this.animationIndex,
    required this.onLongPress,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final TransactionEntity item;
  final TransactionListState state;
  final int animationIndex;
  final VoidCallback onLongPress;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  ConsumerState<TransactionItemWidget> createState() =>
      _TransactionItemWidgetState();
}

class _TransactionItemWidgetState extends ConsumerState<TransactionItemWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300 + (widget.animationIndex * 50)),
      vsync: this,
    );

    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    // Start animation with delay based on index
    Future.delayed(Duration(milliseconds: widget.animationIndex * 50), () {
      if (mounted) {
        _animationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(transactionListNotifierProvider.notifier);
    final isSelected =
        widget.state.selectionMode &&
        widget.state.selectedIds.contains(widget.item.id);

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: Transform.translate(
            offset: Offset(0, _slideAnimation.value),
            child: GestureDetector(
              onLongPress: widget.onLongPress,
              onTap: widget.onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: widget.item.isExpense
                        ? [
                            const Color(0xFFFFEBEE).withOpacity(0.9),
                            const Color(0xFFFFF3E0).withOpacity(0.7),
                          ]
                        : [
                            const Color(0xFFE8F5E9).withOpacity(0.9),
                            const Color(0xFFE0F7FA).withOpacity(0.7),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        (widget.item.isExpense ? Colors.redAccent : Colors.teal)
                            .withOpacity(isSelected ? 0.4 : 0.2),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.item.isExpense ? Colors.red : Colors.green)
                          .withOpacity(isSelected ? 0.2 : 0.1),
                      blurRadius: isSelected ? 8 : 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                transform: Matrix4.identity()..scale(isSelected ? 0.98 : 1.0),
                child: Row(
                  children: [
                    // Selection checkbox
                    if (widget.state.selectionMode)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.only(right: 8),
                        child: Checkbox(
                          value: isSelected,
                          onChanged: (_) =>
                              notifier.toggleSelection(widget.item.id),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),

                    // Enhanced category icon
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: widget.item.isExpense
                              ? [
                                  const Color(0xFFFF8A80),
                                  const Color(0xFFFFD180),
                                ]
                              : [
                                  const Color(0xFF69F0AE),
                                  const Color(0xFF80D8FF),
                                ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color:
                                (widget.item.isExpense
                                        ? Colors.red
                                        : Colors.green)
                                    .withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.item.isExpense
                            ? Icons.south_east_rounded
                            : Icons.north_east_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Transaction details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.title,
                            style: AppTextStyles.sectionTitle(context).copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withOpacity(0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.item.category.name,
                              style: AppTextStyles.caption(context).copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Amount with enhanced styling
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (widget.item.isExpense ? Colors.red : Colors.green)
                                  .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                (widget.item.isExpense
                                        ? Colors.red
                                        : Colors.green)
                                    .withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          '${widget.item.isExpense ? '-' : '+'}${NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(widget.item.amount.abs())}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: widget.item.isExpense
                                ? Colors.red
                                : Colors.green,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),

                    // Action menu (only when not in selection mode)
                    if (!widget.state.selectionMode) ...[
                      const SizedBox(width: 8),
                      _buildActionMenu(context),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionMenu(BuildContext context) {
    final theme = Theme.of(context);

    return PopupMenuButton<String>(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withOpacity(0.8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.colorScheme.outline.withOpacity(0.3)),
        ),
        child: Icon(
          Icons.more_vert_rounded,
          size: 18,
          color: theme.colorScheme.onSurface.withOpacity(0.8),
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 8,
      offset: const Offset(-8, 0),
      onSelected: (value) async {
        if (value == 'edit') {
          widget.onEdit();
        } else if (value == 'delete') {
          widget.onDelete();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(
                Icons.edit_outlined,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Text(
                'Chỉnh sửa',
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
              SizedBox(width: 12),
              Text('Xóa', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }
}

// Enhanced Transaction Tile with better animations and styling
class EnhancedTransactionTile extends StatefulWidget {
  const EnhancedTransactionTile({
    super.key,
    required this.item,
    this.isSelected = false,
    this.animationIndex,
  });

  final TransactionEntity item;
  final bool isSelected;
  final int? animationIndex;

  @override
  State<EnhancedTransactionTile> createState() =>
      _EnhancedTransactionTileState();
}

class _EnhancedTransactionTileState extends State<EnhancedTransactionTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _hoverAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _hoverAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isExpense = widget.item.isExpense;
    final String amountPrefix = isExpense ? '-' : '+';
    final NumberFormat vnd = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
      decimalDigits: 0,
    );
    final String formatted = vnd.format(widget.item.amount.abs());

    return AnimatedBuilder(
      animation: _hoverAnimation,
      builder: (context, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isExpense
                  ? [
                      const Color(0xFFFFEBEE).withOpacity(0.8),
                      const Color(0xFFFFF3E0).withOpacity(0.6),
                    ]
                  : [
                      const Color(0xFFE8F5E9).withOpacity(0.8),
                      const Color(0xFFE0F7FA).withOpacity(0.6),
                    ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: (isExpense ? Colors.redAccent : Colors.teal).withOpacity(
                widget.isSelected ? 0.4 : 0.2,
              ),
              width: widget.isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isExpense ? Colors.red : Colors.green).withOpacity(
                  widget.isSelected ? 0.2 : 0.1,
                ),
                blurRadius: widget.isSelected ? 8 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          transform: Matrix4.identity()..scale(widget.isSelected ? 0.98 : 1.0),
          child: Row(
            children: [
              // Category icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isExpense
                        ? [const Color(0xFFFF8A80), const Color(0xFFFFD180)]
                        : [const Color(0xFF69F0AE), const Color(0xFF80D8FF)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: (isExpense ? Colors.red : Colors.green)
                          .withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  isExpense
                      ? Icons.south_east_rounded
                      : Icons.north_east_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),

              const SizedBox(width: 12),

              // Transaction details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.title,
                      style: AppTextStyles.sectionTitle(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.item.category.name,
                      style: AppTextStyles.caption(context).copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Amount - fixed width for alignment
              SizedBox(
                width: 120,
                child: Text(
                  '$amountPrefix$formatted',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isExpense ? Colors.red : Colors.green,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
