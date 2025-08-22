import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/reports/presentation/notifiers/category_detail_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class CategoryStatsWidget extends ConsumerStatefulWidget {
  const CategoryStatsWidget({super.key});

  @override
  ConsumerState<CategoryStatsWidget> createState() => _CategoryStatsWidgetState();
}

class _CategoryStatsWidgetState extends ConsumerState<CategoryStatsWidget>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<double>> _cardAnimations;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Create staggered animations for each stat card
    _cardAnimations = List.generate(4, (index) {
      final start = index * 0.1;
      final end = start + 0.6;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOutBack),
        ),
      );
    });

    // Start animation with delay
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(categoryDetailNotifierProvider);
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
      decimalDigits: 0,
    );

    if (state.loading) {
      return _buildLoadingState(theme);
    }

    final category = state.category;
    if (category == null) {
      return const SizedBox.shrink();
    }

    final color = category.colorValue != 0
        ? Color(category.colorValue)
        : theme.colorScheme.primary;

    return Container(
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
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.analytics_rounded,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Thống kê chi tiết',
                style: AppTextStyles.sectionTitle(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Stats Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              // Total Amount
              AnimatedBuilder(
                animation: _cardAnimations[0],
                builder: (context, child) {
                  return Transform.scale(
                    scale: _cardAnimations[0].value,
                    child: _buildStatCard(
                      context,
                      theme,
                      color,
                      'Tổng tiền',
                      currencyFormat.format(state.totalAmount),
                      Icons.account_balance_wallet_rounded,
                      0,
                    ),
                  );
                },
              ),

              // Transaction Count
              AnimatedBuilder(
                animation: _cardAnimations[1],
                builder: (context, child) {
                  return Transform.scale(
                    scale: _cardAnimations[1].value,
                    child: _buildStatCard(
                      context,
                      theme,
                      color,
                      'Số giao dịch',
                      '${state.transactionCount}',
                      Icons.receipt_long_rounded,
                      1,
                    ),
                  );
                },
              ),

              // Average Amount
              AnimatedBuilder(
                animation: _cardAnimations[2],
                builder: (context, child) {
                  return Transform.scale(
                    scale: _cardAnimations[2].value,
                    child: _buildStatCard(
                      context,
                      theme,
                      color,
                      'Trung bình/giao dịch',
                      currencyFormat.format(state.averageAmount),
                      Icons.trending_up_rounded,
                      2,
                    ),
                  );
                },
              ),

              // Average Per Day
              AnimatedBuilder(
                animation: _cardAnimations[3],
                builder: (context, child) {
                  return Transform.scale(
                    scale: _cardAnimations[3].value,
                    child: _buildStatCard(
                      context,
                      theme,
                      color,
                      'Trung bình/ngày',
                      currencyFormat.format(state.averagePerDay),
                      Icons.calendar_today_rounded,
                      3,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    ThemeData theme,
    Color color,
    String title,
    String value,
    IconData icon,
    int index,
  ) {
    final cardColors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
    ];
    final cardColor = cardColors[index % cardColors.length];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cardColor.withValues(alpha: 0.1),
            cardColor.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cardColor.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: cardColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: cardColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: cardColor,
              size: 18,
            ),
          ),

          const Spacer(),

          // Value and Title
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTextStyles.sectionTitle(context).copyWith(
                  color: cardColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: AppTextStyles.caption(context).copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Đang tải thống kê...',
              style: AppTextStyles.bodyMuted(context),
            ),
          ],
        ),
      ),
    );
  }
}
