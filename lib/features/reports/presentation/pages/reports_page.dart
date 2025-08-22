import 'package:coinkeeper/features/reports/presentation/notifiers/report_notifier.dart';
import 'package:coinkeeper/features/reports/presentation/widgets/report_chart.dart';
import 'package:coinkeeper/features/reports/presentation/widgets/report_empty_state.dart';
import 'package:coinkeeper/features/reports/presentation/widgets/report_header.dart';
import 'package:coinkeeper/features/reports/presentation/widgets/report_list.dart';
import 'package:coinkeeper/features/reports/presentation/widgets/trend_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage>
    with TickerProviderStateMixin {
  late AnimationController _pageController;
  late Animation<double> _pageAnimation;

  @override
  void initState() {
    super.initState();

    _pageController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _pageAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pageController, curve: Curves.easeOut));

    // Start page animation
    _pageController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reportNotifierProvider);
    final notifier = ref.read(reportNotifierProvider.notifier);

    // Watch category changes to trigger report reload
    ref.watch(categoryWatcherProvider);

    return Scaffold(
      body: FadeTransition(
        opacity: _pageAnimation,
        child: RefreshIndicator(
          onRefresh: () async {
            await notifier.loadRange(state.from, state.to);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header Section
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: ReportHeader(),
                ),
              ),

              // Content based on state
              if (state.loading)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            strokeWidth: 4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Đang tải báo cáo...',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withOpacity(0.7),
                              ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (state.items.isEmpty)
                const SliverFillRemaining(child: ReportEmptyState())
              else
                SliverList(
                  delegate: SliverChildListDelegate([
                    // Chart Section
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: ReportChart(),
                    ),

                    // Trend Chart Section
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: TrendChart(),
                    ),

                    // List Section
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: ReportList(),
                    ),
                  ]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
