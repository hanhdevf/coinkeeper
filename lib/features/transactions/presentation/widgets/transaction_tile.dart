import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/transactions/domain/entities/transaction.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionTile extends StatefulWidget {
  const TransactionTile({
    super.key,
    required this.item,
    this.isSelected = false,
    this.animationIndex,
  });

  final TransactionEntity item;
  final bool isSelected;
  final int? animationIndex;

  @override
  State<TransactionTile> createState() => _TransactionTileState();
}

class _TransactionTileState extends State<TransactionTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _elevationAnimation = Tween<double>(begin: 2.0, end: 8.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Start animation with stagger
    Future.delayed(
      Duration(milliseconds: (widget.animationIndex ?? 0) * 50),
      () {
        if (mounted) {
          _animationController.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isExpense = widget.item.isExpense;
    final String amountPrefix = isExpense ? '-' : '+';
    final TextStyle amountStyle = isExpense
        ? AppTextStyles.amountExpense(context)
        : AppTextStyles.amountIncome(context);
    final NumberFormat vnd = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
      decimalDigits: 0,
    );
    final String formatted = vnd.format(widget.item.amount.abs());

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isExpense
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
                  blurRadius: widget.isSelected ? _elevationAnimation.value : 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            transform: Matrix4.identity()
              ..scale(widget.isSelected ? 0.98 : 1.0),
            child: Row(
              children: [
                // Enhanced category icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isExpense
                          ? [const Color(0xFFFF8A80), const Color(0xFFFFD180)]
                          : [const Color(0xFF69F0AE), const Color(0xFF80D8FF)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: (isExpense ? Colors.red : Colors.green)
                            .withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    isExpense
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
                        style: AppTextStyles.sectionTitle(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600, fontSize: 16),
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
                          color: theme.colorScheme.surfaceContainerHighest.withOpacity(
                            0.5,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.item.category.name,
                          style: AppTextStyles.caption(context).copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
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

                // Amount with enhanced styling - fixed width for alignment
                SizedBox(
                  width: 120,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: (isExpense ? Colors.red : Colors.green).withOpacity(
                        0.1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (isExpense ? Colors.red : Colors.green)
                            .withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      '$amountPrefix$formatted',
                      style: amountStyle.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
