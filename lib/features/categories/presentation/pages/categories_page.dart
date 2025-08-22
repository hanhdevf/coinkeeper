import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/categories/presentation/notifiers/category_notifier.dart';
import 'package:coinkeeper/features/categories/presentation/widgets/category_card.dart';
import 'package:coinkeeper/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:coinkeeper/features/categories/presentation/widgets/category_empty_state.dart';
import 'package:coinkeeper/features/categories/presentation/widgets/category_info_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage>
    with TickerProviderStateMixin {
  late AnimationController _pageAnimationController;
  late Animation<double> _pageAnimation;

  @override
  void initState() {
    super.initState();
    _pageAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _pageAnimation = CurvedAnimation(
      parent: _pageAnimationController,
      curve: Curves.easeOutCubic,
    );
    _pageAnimationController.forward();
  }

  @override
  void dispose() {
    _pageAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(categoryNotifierProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,

      body: FadeTransition(
        opacity: _pageAnimation,
        child: _buildBody(context, state, ref),
      ),
      floatingActionButton: FadeTransition(
        opacity: _pageAnimation,
        child: FloatingActionButton.extended(
          onPressed: () => CategoryDialogs.showAddDialog(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('Thêm danh mục'),
          tooltip: 'Thêm danh mục mới',
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, dynamic state, WidgetRef ref) {
    if (state.loading) {
      return const Center(
        child: CircularProgressIndicator.adaptive(),
      );
    }

    if (state.items.isEmpty) {
      return CategoryEmptyState(
        onAddCategory: () => CategoryDialogs.showAddDialog(context, ref),
      );
    }

    return _buildCategoryList(context, state, ref);
  }



  Widget _buildCategoryList(BuildContext context, dynamic state, WidgetRef ref) {
    return Column(
      children: [
        // Info card with minimal top spacing
        SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.5),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: _pageAnimationController,
            curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
          )),
          child: FadeTransition(
            opacity: CurvedAnimation(
              parent: _pageAnimationController,
              curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
            ),
            child: const CategoryInfoCard(),
          ),
        ),
        // Category list
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              // Refresh categories
              ref.invalidate(categoryNotifierProvider);
            },
            child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 100.0), // Space for FAB
              itemCount: state.items.length,
              onReorder: (oldIndex, newIndex) async {
                final notifier = ref.read(categoryNotifierProvider.notifier);
                await _onReorder(
                  context,
                  notifier,
                  state.items,
                  oldIndex,
                  newIndex,
                );
              },
              itemBuilder: (context, index) {
                final cat = state.items[index];
                return AnimatedBuilder(
                  key: ValueKey(cat.id), // Key moved to AnimatedBuilder
                  animation: _pageAnimation,
                  builder: (context, child) {
                    final delay = index * 0.1;
                    final animationValue = Curves.easeOutCubic.transform(
                      (_pageAnimation.value - delay).clamp(0.0, 1.0),
                    );

                    return Transform.translate(
                      offset: Offset(0, 30 * (1 - animationValue)),
                      child: Opacity(
                        opacity: animationValue,
                        child: CategoryCard(
                          category: cat,
                          index: index,
                          onTap: () => CategoryDialogs.showEditDialog(context, ref, cat),
                          onDelete: () => CategoryDialogs.showDeleteConfirmation(context, ref, cat),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }



  Future<void> _onReorder(
    BuildContext context,
    CategoryNotifier notifier,
    List<CategoryEntity> items,
    int oldIndex,
    int newIndex,
  ) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final updated = [...items];
    final item = updated.removeAt(oldIndex);
    updated.insert(newIndex, item);
    final orderedIds = updated.map((e) => e.id).toList();
    if (notifier is CategoryNotifierWithReorder) {
      await notifier.reorderByIds(orderedIds);
    }
  }
}
