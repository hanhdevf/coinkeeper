import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class ScaffoldWithNav extends StatelessWidget {
  const ScaffoldWithNav({super.key, required this.child, required this.routes});

  final Widget child;
  final List<Destination> routes;

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    final int currentIndex = routes.indexWhere(
      (d) => location.startsWith(d.path),
    );
    final int safeIndex = currentIndex == -1 ? 0 : currentIndex;

    return Scaffold(
      appBar: EnhancedAppBar(
        title: routes[safeIndex].title,
        selectedIndex: safeIndex,
      ),
      body: child,
      bottomNavigationBar: EnhancedNavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (int idx) {
          final dest = routes[idx];
          if (!location.startsWith(dest.path)) {
            context.go(dest.path);
          }
        },
        destinations: routes,
      ),
    );
  }
}

class Destination {
  const Destination({
    required this.path,
    required this.icon,
    required this.label,
    required this.title,
  });

  final String path;
  final IconData icon;
  final String label;
  final String title;
}

List<Destination> defaultDestinations() => const [
  Destination(
    path: '/transactions',
    icon: Icons.list_alt_rounded,
    label: 'Giao dịch',
    title: 'Transactions',
  ),
  Destination(
    path: '/reports',
    icon: Icons.pie_chart_rounded,
    label: 'Báo cáo',
    title: 'Reports',
  ),
  Destination(
    path: '/categories',
    icon: Icons.category_rounded,
    label: 'Danh mục',
    title: 'Categories',
  ),
];

class EnhancedNavigationBar extends StatefulWidget {
  const EnhancedNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<Destination> destinations;

  @override
  State<EnhancedNavigationBar> createState() => _EnhancedNavigationBarState();
}

class _EnhancedNavigationBarState extends State<EnhancedNavigationBar> {

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.surface,
                colorScheme.surface.withOpacity(0.95),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
                spreadRadius: 0,
              ),
              BoxShadow(
                color: colorScheme.primary.withOpacity(0.05),
                blurRadius: 40,
                offset: const Offset(0, 16),
                spreadRadius: 0,
              ),
            ],
            border: Border.all(
              color: colorScheme.outline.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: NavigationBar(
              selectedIndex: widget.selectedIndex,
              onDestinationSelected: (index) {
                // Add haptic feedback
                HapticFeedback.lightImpact();
                widget.onDestinationSelected(index);
              },
              backgroundColor: Colors.transparent,
              elevation: 0,
              indicatorColor: Colors.transparent, // Remove default indicator
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: widget.destinations.map((destination) {
                final isSelected = widget.destinations.indexOf(destination) == widget.selectedIndex;
                return NavigationDestination(
                  icon: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: isSelected
                        ? colorScheme.primary.withOpacity(0.15)
                        : Colors.transparent,
                      border: isSelected
                        ? Border.all(
                            color: colorScheme.primary.withOpacity(0.4),
                            width: 1.5,
                          )
                        : null,
                      boxShadow: isSelected ? [
                        BoxShadow(
                          color: colorScheme.primary.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ] : null,
                    ),
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      scale: isSelected ? 1.1 : 1.0,
                      child: Icon(
                        destination.icon,
                        color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurface.withOpacity(0.6),
                        size: 24,
                      ),
                    ),
                  ),
                  label: destination.label,
                );
              }).toList(),
            ),
          ),
        );
  }
}

class EnhancedAppBar extends StatefulWidget implements PreferredSizeWidget {
  const EnhancedAppBar({
    super.key,
    required this.title,
    required this.selectedIndex,
  });

  final String title;
  final int selectedIndex;

  @override
  State<EnhancedAppBar> createState() => _EnhancedAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _EnhancedAppBarState extends State<EnhancedAppBar>
    with TickerProviderStateMixin {
  late AnimationController _titleAnimationController;
  late Animation<double> _titleSlideAnimation;
  late Animation<double> _titleFadeAnimation;

  @override
  void initState() {
    super.initState();
    _titleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _titleSlideAnimation = Tween<double>(
      begin: 30.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _titleAnimationController,
      curve: Curves.easeOutCubic,
    ));

    _titleFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _titleAnimationController,
      curve: Curves.easeOut,
    ));

    _titleAnimationController.forward();
  }

  @override
  void didUpdateWidget(EnhancedAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title) {
      _titleAnimationController.reset();
      _titleAnimationController.forward();
    }
  }

  @override
  void dispose() {
    _titleAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: _titleAnimationController,
      builder: (context, child) {
        return AppBar(
          backgroundColor: colorScheme.surface.withOpacity(0.95),
          foregroundColor: colorScheme.onSurface,
          elevation: 0,
          centerTitle: true,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colorScheme.surface,
                  colorScheme.surface.withOpacity(0.95),
                ],
              ),
            ),
          ),
          title: Transform.translate(
            offset: Offset(0, _titleSlideAnimation.value),
            child: FadeTransition(
              opacity: _titleFadeAnimation,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          colorScheme.primary.withOpacity(0.1),
                          colorScheme.secondary.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colorScheme.primary.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      _getIconForIndex(widget.selectedIndex),
                      color: colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    widget.title,
                    style: AppTextStyles.appBarTitle(context).copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.transparent,
                    colorScheme.outline.withOpacity(0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _getIconForIndex(int index) {
    switch (index) {
      case 0:
        return Icons.list_alt_rounded;
      case 1:
        return Icons.pie_chart_rounded;
      case 2:
        return Icons.category_rounded;
      default:
        return Icons.apps_rounded;
    }
  }
}
