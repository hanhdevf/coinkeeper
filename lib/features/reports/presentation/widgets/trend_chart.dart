import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/reports/presentation/notifiers/report_notifier.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class TrendChart extends ConsumerStatefulWidget {
  const TrendChart({super.key});

  @override
  ConsumerState<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends ConsumerState<TrendChart>
    with TickerProviderStateMixin {
  late AnimationController _chartController;
  late AnimationController _barsController;
  late Animation<double> _chartAnimation;
  late Animation<double> _barsAnimation;
  int touchedIndex = -1;

  @override
  void initState() {
    super.initState();

    _chartController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _barsController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _chartAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _chartController, curve: Curves.easeOut));

    _barsAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _barsController, curve: Curves.easeOutBack),
    );

    // Start animations
    _chartController.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _barsController.forward();
    });
  }

  @override
  void dispose() {
    _chartController.dispose();
    _barsController.dispose();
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

    return FadeTransition(
      opacity: _chartAnimation,
      child: Container(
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chart Title with Animation
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.bar_chart_rounded,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Xu hướng theo danh mục',
                  style: AppTextStyles.sectionTitle(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Top ${state.items.length}',
                    style: AppTextStyles.caption(context).copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Enhanced Bar Chart
            AnimatedBuilder(
              animation: _barsAnimation,
              builder: (context, child) {
                return SizedBox(
                  height: 250,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: _getMaxValue(state) * 1.2,
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (group) =>
                              theme.colorScheme.inverseSurface,
                          tooltipBorder: BorderSide.none,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final item = state.items[groupIndex];
                            return BarTooltipItem(
                              '${item.category.name}\n',
                              TextStyle(
                                color: theme.colorScheme.onInverseSurface,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              children: [
                                TextSpan(
                                  text: NumberFormat.currency(
                                    locale: 'vi_VN',
                                    symbol: '₫',
                                    decimalDigits: 0,
                                  ).format(item.total),
                                  style: TextStyle(
                                    color: theme.colorScheme.onInverseSurface
                                        .withOpacity(0.8),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        touchCallback: (FlTouchEvent event, barTouchResponse) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                barTouchResponse == null ||
                                barTouchResponse.spot == null) {
                              touchedIndex = -1;
                              return;
                            }
                            touchedIndex =
                                barTouchResponse.spot!.touchedBarGroupIndex;
                          });
                        },
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= 0 &&
                                  value.toInt() < state.items.length) {
                                final item = state.items[value.toInt()];
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    _truncateText(item.category.name, 8),
                                    style: AppTextStyles.caption(
                                      context,
                                    ).copyWith(fontSize: 10),
                                    textAlign: TextAlign.center,
                                  ),
                                );
                              }
                              return const Text('');
                            },
                            reservedSize: 40,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 60,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                _formatCurrency(value),
                                style: AppTextStyles.caption(
                                  context,
                                ).copyWith(fontSize: 10),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: _buildBarGroups(state, theme),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: _getMaxValue(state) / 5,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: theme.colorScheme.outline.withOpacity(0.1),
                            strokeWidth: 1,
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // Legend
            _buildLegend(state, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Container(
      height: 350,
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
              'Đang tải biểu đồ...',
              style: AppTextStyles.bodyMuted(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Container(
      height: 350,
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
                Icons.bar_chart_rounded,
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
              'Chưa có giao dịch nào để hiển thị biểu đồ',
              style: AppTextStyles.bodyMuted(context),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups(ReportState state, ThemeData theme) {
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

    return state.items.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;

      // Use category's color if available, otherwise use fallback color
      final color = item.category.colorValue != 0
          ? Color(item.category.colorValue)
          : fallbackColors[index % fallbackColors.length];
      final isTouched = index == touchedIndex;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: item.total * _barsAnimation.value,
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [color, color.withOpacity(0.7)],
            ),
            width: isTouched ? 20 : 16,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: _getMaxValue(state) * 1.2,
              color: color.withOpacity(0.1),
            ),
          ),
        ],
      );
    }).toList();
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

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: state.items.take(5).toList().asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;

        // Use category's color if available, otherwise use fallback color
        final color = item.category.colorValue != 0
            ? Color(item.category.colorValue)
            : fallbackColors[index % fallbackColors.length];

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  _getCategoryIcon(item.category),
                  color: Colors.white,
                  size: 10,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _truncateText(item.category.name, 12),
                style: AppTextStyles.caption(
                  context,
                ).copyWith(color: color, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  double _getMaxValue(ReportState state) {
    if (state.items.isEmpty) return 0;
    return state.items
        .map((item) => item.total)
        .reduce((a, b) => a > b ? a : b);
  }

  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }

  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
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
