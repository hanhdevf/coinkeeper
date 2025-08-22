import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/reports/presentation/notifiers/report_notifier.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ReportChart extends ConsumerStatefulWidget {
  const ReportChart({super.key});

  @override
  ConsumerState<ReportChart> createState() => _ReportChartState();
}

class _ReportChartState extends ConsumerState<ReportChart>
    with TickerProviderStateMixin {
  late AnimationController _chartController;
  late AnimationController _legendController;
  late Animation<double> _chartAnimation;
  late Animation<double> _legendAnimation;
  int touchedIndex = -1;

  @override
  void initState() {
    super.initState();

    _chartController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _legendController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _chartAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _chartController, curve: Curves.easeOutBack),
    );

    _legendAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _legendController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    // Start animations
    _chartController.forward();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _legendController.forward();
    });
  }

  @override
  void dispose() {
    _chartController.dispose();
    _legendController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reportNotifierProvider);
    final theme = Theme.of(context);

    if (state.loading) {
      return _buildLoadingState(theme);
    }

    if (state.items.isEmpty) {
      return _buildEmptyState(theme);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.surface,
            theme.colorScheme.surface.withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          // Chart Title with Animation
          FadeTransition(
            opacity: _chartAnimation,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.pie_chart_rounded,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Phân bổ theo danh mục',
                  style: AppTextStyles.sectionTitle(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Enhanced Pie Chart
          AnimatedBuilder(
            animation: _chartAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _chartAnimation.value,
                child: SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback: (FlTouchEvent event, pieTouchResponse) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                pieTouchResponse == null ||
                                pieTouchResponse.touchedSection == null) {
                              touchedIndex = -1;
                              return;
                            }
                            touchedIndex = pieTouchResponse
                                .touchedSection!
                                .touchedSectionIndex;
                          });
                        },
                      ),
                      borderData: FlBorderData(show: false),
                      sectionsSpace: 2,
                      centerSpaceRadius: 60,
                      sections: _buildPieChartSections(state),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          // Enhanced Legend
          FadeTransition(
            opacity: _legendAnimation,
            child: _buildLegend(state, theme),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.1)),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Đang tải dữ liệu...',
              style: AppTextStyles.bodyMuted(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.surface,
            theme.colorScheme.surface.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.1)),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.pie_chart_outline_rounded,
                size: 48,
                color: theme.colorScheme.primary.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Không có dữ liệu',
              style: AppTextStyles.sectionTitle(context),
            ),
            const SizedBox(height: 8),
            Text(
              'Chưa có giao dịch nào trong khoảng thời gian này',
              style: AppTextStyles.bodyMuted(context),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(ReportState state) {
    // Fallback colors for cases where category doesn't have a color
    final fallbackColors = [
      const Color(0xFF6366F1), // Indigo
      const Color(0xFF8B5CF6), // Purple
      const Color(0xFFEC4899), // Pink
      const Color(0xFFF59E0B), // Amber
      const Color(0xFF10B981), // Emerald
      const Color(0xFF3B82F6), // Blue
      const Color(0xFFEF4444), // Red
      const Color(0xFF06B6D4), // Cyan
      const Color(0xFF84CC16), // Lime
      const Color(0xFFF97316), // Orange
    ];

    return state.items.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      final isTouched = index == touchedIndex;
      final fontSize = isTouched ? 16.0 : 12.0;
      final radius = isTouched ? 65.0 : 55.0;

      // Use category's color if available, otherwise use fallback color
      final color = item.category.colorValue != 0
          ? Color(item.category.colorValue)
          : fallbackColors[index % fallbackColors.length];

      return PieChartSectionData(
        color: color,
        value: item.total,
        title: isTouched
            ? '${((item.total / state.items.map((e) => e.total).reduce((a, b) => a + b)) * 100).toStringAsFixed(1)}%'
            : '',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            Shadow(
              color: Colors.black.withOpacity(0.3),
              offset: const Offset(1, 1),
              blurRadius: 2,
            ),
          ],
        ),
        badgeWidget: isTouched ? _buildBadge(item.category.name, color) : null,
        badgePositionPercentageOffset: 1.3,
      );
    }).toList();
  }

  Widget _buildBadge(String categoryName, Color color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        categoryName,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildLegend(ReportState state, ThemeData theme) {
    // Fallback colors for cases where category doesn't have a color
    final fallbackColors = [
      const Color(0xFF6366F1),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFFF59E0B),
      const Color(0xFF10B981),
      const Color(0xFF3B82F6),
      const Color(0xFFEF4444),
      const Color(0xFF06B6D4),
      const Color(0xFF84CC16),
      const Color(0xFFF97316),
    ];

    return Column(
      children: state.items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;

        // Use category's color if available, otherwise use fallback color
        final color = item.category.colorValue != 0
            ? Color(item.category.colorValue)
            : fallbackColors[index % fallbackColors.length];

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 300 + (index * 100)),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Transform.scale(
              scale: value.clamp(0.0, 1.2),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        _getCategoryIcon(item.category),
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.category.name,
                        style: AppTextStyles.body(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '${((item.total / state.items.map((e) => e.total).reduce((a, b) => a + b)) * 100).toStringAsFixed(1)}%',
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(color: color, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      NumberFormat.currency(
                        locale: 'vi_VN',
                        symbol: '₫',
                        decimalDigits: 0,
                      ).format(item.total),
                      style: AppTextStyles.body(
                        context,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }

  IconData _getCategoryIcon(CategoryEntity category) {
    // Use category's icon if available, otherwise use fallback based on name
    if (category.iconCode != 0) {
      return IconData(
        category.iconCode,
        fontFamily: Icons.label.fontFamily,
        fontPackage: Icons.label.fontPackage,
      );
    }

    // Fallback icon mapping based on category name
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
}
