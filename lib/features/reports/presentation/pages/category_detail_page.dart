import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/reports/domain/entities/spending_item.dart';
import 'package:coinkeeper/features/reports/presentation/notifiers/category_detail_notifier.dart';
import 'package:coinkeeper/features/reports/presentation/widgets/category_stats_widget.dart';
import 'package:coinkeeper/features/reports/presentation/widgets/category_transaction_list.dart';
import 'package:coinkeeper/features/reports/presentation/widgets/category_trend_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CategoryDetailPage extends ConsumerStatefulWidget {
  final SpendingItem spendingItem;
  final DateTime fromDate;
  final DateTime toDate;
  final bool isExpense;

  const CategoryDetailPage({
    super.key,
    required this.spendingItem,
    required this.fromDate,
    required this.toDate,
    required this.isExpense,
  });

  @override
  ConsumerState<CategoryDetailPage> createState() => _CategoryDetailPageState();
}

class _CategoryDetailPageState extends ConsumerState<CategoryDetailPage>
    with TickerProviderStateMixin {
  late AnimationController _pageController;
  late AnimationController _headerController;
  late Animation<double> _pageAnimation;
  late Animation<Offset> _headerSlideAnimation;
  late Animation<double> _headerFadeAnimation;

  @override
  void initState() {
    super.initState();

    _pageController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _headerController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _pageAnimation = CurvedAnimation(
      parent: _pageController,
      curve: Curves.easeOutCubic,
    );

    _headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOutBack,
    ));

    _headerFadeAnimation = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );

    // Start animations
    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _pageController.forward();
    });

    // Load category details
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(categoryDetailNotifierProvider.notifier).loadCategoryDetails(
            widget.spendingItem.category,
            widget.fromDate,
            widget.toDate,
            widget.isExpense,
          );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _headerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = widget.spendingItem.category;
    final color = category.colorValue != 0
        ? Color(category.colorValue)
        : theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: FadeTransition(
        opacity: _pageAnimation,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Custom App Bar
            _buildSliverAppBar(context, theme, category, color),

            // Content
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Stats Widget
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: _pageController,
                      curve: const Interval(0.2, 0.8, curve: Curves.easeOut),
                    )),
                    child: const CategoryStatsWidget(),
                  ),

                  const SizedBox(height: 16),

                  // Trend Chart
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: _pageController,
                      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
                    )),
                    child: const CategoryTrendChart(),
                  ),

                  const SizedBox(height: 16),

                  // Transaction List
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: _pageController,
                      curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
                    )),
                    child: const CategoryTransactionList(),
                  ),

                  const SizedBox(height: 100), // Space for bottom padding
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(
    BuildContext context,
    ThemeData theme,
    CategoryEntity category,
    Color color,
  ) {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      backgroundColor: color,
      foregroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color,
                color.withValues(alpha: 0.8),
              ],
            ),
          ),
          child: SafeArea(
            child: SlideTransition(
              position: _headerSlideAnimation,
              child: FadeTransition(
                opacity: _headerFadeAnimation,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 50, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          _getCategoryIcon(category),
                          color: Colors.white,
                          size: 24,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Category Name
                      Text(
                        category.name,
                        style: AppTextStyles.pageTitle(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      // Period Info
                      Text(
                        '${_formatDate(widget.fromDate)} - ${_formatDate(widget.toDate)}',
                        style: AppTextStyles.body(context).copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(CategoryEntity category) {
    if (category.iconCode != 0) {
      return IconData(
        category.iconCode,
        fontFamily: Icons.label.fontFamily,
        fontPackage: Icons.label.fontPackage,
      );
    }

    // Fallback icon mapping
    final name = category.name.toLowerCase();
    if (name.contains('ăn') || name.contains('food')) {
      return Icons.restaurant_rounded;
    }
    if (name.contains('xăng') || name.contains('xe')) {
      return Icons.local_gas_station_rounded;
    }
    if (name.contains('mua') || name.contains('shopping')) {
      return Icons.shopping_bag_rounded;
    }
    if (name.contains('giải trí')) return Icons.movie_rounded;
    if (name.contains('y tế')) return Icons.local_hospital_rounded;
    if (name.contains('giáo dục')) return Icons.school_rounded;
    if (name.contains('nhà')) return Icons.home_rounded;
    return Icons.category_rounded;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
