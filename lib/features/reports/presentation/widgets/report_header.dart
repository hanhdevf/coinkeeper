import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/reports/presentation/notifiers/report_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ReportHeader extends ConsumerStatefulWidget {
  const ReportHeader({super.key});

  @override
  ConsumerState<ReportHeader> createState() => _ReportHeaderState();
}

class _ReportHeaderState extends ConsumerState<ReportHeader>
    with TickerProviderStateMixin {
  late AnimationController _titleController;
  late AnimationController _segmentController;
  late Animation<double> _titleFadeAnimation;
  late Animation<Offset> _titleSlideAnimation;
  late Animation<double> _segmentScaleAnimation;

  @override
  void initState() {
    super.initState();

    _titleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _segmentController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _titleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _titleController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _titleSlideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _titleController,
            curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
          ),
        );

    _segmentScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _segmentController, curve: Curves.easeOutBack),
    );

    // Start animations
    _titleController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _segmentController.forward();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _segmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reportNotifierProvider);
    final theme = Theme.of(context);

    return Container(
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
          // Header Row - Title and Date Picker in one line
          FadeTransition(
            opacity: _titleFadeAnimation,
            child: SlideTransition(
              position: _titleSlideAnimation,
              child: Row(
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.primary.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.analytics_rounded,
                      color: theme.colorScheme.onPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Title and Date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Báo cáo chi tiêu',
                          style: AppTextStyles.sectionTitle(
                            context,
                          ).copyWith(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${DateFormat('dd/MM/yyyy').format(state.from)} - ${DateFormat('dd/MM/yyyy').format(state.to)}',
                          style: AppTextStyles.caption(context).copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Date Picker Button
                  _buildDatePickerButton(context),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Segmented Button - Full width
          AnimatedBuilder(
            animation: _segmentScaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _segmentScaleAnimation.value.clamp(0.0, 1.1),
                child: child,
              );
            },
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.shadow.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => ref
                          .read(reportNotifierProvider.notifier)
                          .setReportType(true),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: state.isExpense
                              ? Colors.red.shade600
                              : theme.colorScheme.surface,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                          border: Border.all(
                            color: theme.colorScheme.outline.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.trending_down_rounded,
                              size: 18,
                              color: state.isExpense
                                  ? Colors.white
                                  : Colors.red.shade600,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Chi tiêu',
                              style: TextStyle(
                                color: state.isExpense
                                    ? Colors.white
                                    : theme.colorScheme.onSurface,
                                fontWeight: state.isExpense
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => ref
                          .read(reportNotifierProvider.notifier)
                          .setReportType(false),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: !state.isExpense
                              ? Colors.green.shade600
                              : theme.colorScheme.surface,
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                          border: Border.all(
                            color: theme.colorScheme.outline.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.trending_up_rounded,
                              size: 18,
                              color: !state.isExpense
                                  ? Colors.white
                                  : Colors.green.shade600,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Thu nhập',
                              style: TextStyle(
                                color: !state.isExpense
                                    ? Colors.white
                                    : theme.colorScheme.onSurface,
                                fontWeight: !state.isExpense
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePickerButton(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
      ),
      child: PopupMenuButton<String>(
        icon: Container(
          padding: const EdgeInsets.all(8),
          child: Icon(
            Icons.date_range_rounded,
            color: theme.colorScheme.primary,
            size: 18,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 8,
        onSelected: (value) => _handleDateSelection(value),
        itemBuilder: (context) => [
          _buildPopupMenuItem('this', 'Tháng này', Icons.today_rounded),
          _buildPopupMenuItem('last', 'Tháng trước', Icons.last_page_rounded),
          _buildPopupMenuItem(
            'custom',
            'Tùy chọn...',
            Icons.edit_calendar_rounded,
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem(
    String value,
    String text,
    IconData icon,
  ) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [Icon(icon, size: 18), const SizedBox(width: 12), Text(text)],
      ),
    );
  }

  Future<void> _handleDateSelection(String value) async {
    final now = DateTime.now();

    if (value == 'this') {
      final from = DateTime(now.year, now.month, 1);
      final to = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
      await ref.read(reportNotifierProvider.notifier).loadRange(from, to);
    } else if (value == 'last') {
      final lastMonth = DateTime(now.year, now.month - 1, 1);
      final from = DateTime(lastMonth.year, lastMonth.month, 1);
      final to = DateTime(
        lastMonth.year,
        lastMonth.month + 1,
        0,
        23,
        59,
        59,
        999,
      );
      await ref.read(reportNotifierProvider.notifier).loadRange(from, to);
    } else if (value == 'custom') {
      final state = ref.read(reportNotifierProvider);
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(now.year - 2),
        lastDate: DateTime(now.year + 2),
        initialDateRange: DateTimeRange(start: state.from, end: state.to),
      );

      if (picked != null) {
        final from = DateTime(
          picked.start.year,
          picked.start.month,
          picked.start.day,
        );
        final to = DateTime(
          picked.end.year,
          picked.end.month,
          picked.end.day,
          23,
          59,
          59,
          999,
        );
        await ref.read(reportNotifierProvider.notifier).loadRange(from, to);
      }
    }
  }
}
