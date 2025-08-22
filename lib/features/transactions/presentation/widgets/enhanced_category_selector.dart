import 'package:coinkeeper/core/database/providers.dart';
import 'package:coinkeeper/core/database/app_database.dart';
import 'package:coinkeeper/core/theme/app_palette.dart';
import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EnhancedCategorySelector extends ConsumerStatefulWidget {
  const EnhancedCategorySelector({
    super.key,
    required this.onCategorySelected,
    this.selectedCategoryId,
    this.isExpense = true,
  });

  final Function(int?) onCategorySelected;
  final int? selectedCategoryId;
  final bool isExpense;

  @override
  ConsumerState<EnhancedCategorySelector> createState() => _EnhancedCategorySelectorState();
}

class _EnhancedCategorySelectorState extends ConsumerState<EnhancedCategorySelector>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final TextEditingController _searchController = TextEditingController();
  List<CategoryEntry> _filteredCategories = [];
  List<CategoryEntry> _allCategories = [];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _searchController.addListener(_onSearchChanged);
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCategories = _allCategories.where((category) {
        return category.name.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _showCategoryBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildCategoryBottomSheet(),
    );
  }

  Widget _buildCategoryBottomSheet() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Chọn danh mục',
                  style: AppTextStyles.headlineSmall(context).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm danh mục...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged();
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppPalette.inputBackground,
              ),
            ),
          ),
          
          // Categories Grid
          Expanded(
            child: FutureBuilder<List<CategoryEntry>>(
              future: ref.read(categoryDaoProvider).getAllCategories(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                _allCategories = snapshot.data ?? [];
                if (_filteredCategories.isEmpty && _searchController.text.isEmpty) {
                  _filteredCategories = _allCategories;
                }
                
                if (_filteredCategories.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Không tìm thấy danh mục',
                          style: AppTextStyles.bodyLarge(context).copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                return AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: GridView.builder(
                          padding: const EdgeInsets.all(20),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1,
                          ),
                          itemCount: _filteredCategories.length,
                          itemBuilder: (context, index) {
                            final category = _filteredCategories[index];
                            final isSelected = category.id == widget.selectedCategoryId;
                            
                            return _buildCategoryCard(category, isSelected);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(CategoryEntry category, bool isSelected) {
    return Material(
      color: isSelected
          ? AppPalette.primary
          : AppPalette.inputBackground,
      borderRadius: BorderRadius.circular(16),
      elevation: isSelected ? 4 : 2,
      shadowColor: AppPalette.shadow,
      child: InkWell(
        onTap: () {
          widget.onCategorySelected(category.id);
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(16),
        splashColor: AppPalette.primary.withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppPalette.primary : AppPalette.inputBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppPalette.textOnPrimary
                      : _getCategoryColor(category.name),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(category.name),
                  color: isSelected ? AppPalette.primary : Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                category.name,
                style: AppTextStyles.caption(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppPalette.textOnPrimary
                      : AppPalette.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String categoryName) {
    final colors = [
      AppPalette.primary,
      AppPalette.secondary,
      AppPalette.success,
      AppPalette.warning,
      const Color(0xFFE74C3C),
      const Color(0xFF9B59B6),
      const Color(0xFF1ABC9C),
      const Color(0xFFF39C12),
    ];
    
    final index = categoryName.hashCode % colors.length;
    return colors[index.abs()];
  }

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();
    
    if (name.contains('ăn') || name.contains('thức ăn') || name.contains('food')) {
      return Icons.restaurant;
    } else if (name.contains('đi lại') || name.contains('xe') || name.contains('transport')) {
      return Icons.directions_car;
    } else if (name.contains('giải trí') || name.contains('entertainment')) {
      return Icons.movie;
    } else if (name.contains('mua sắm') || name.contains('shopping')) {
      return Icons.shopping_bag;
    } else if (name.contains('sức khỏe') || name.contains('health')) {
      return Icons.local_hospital;
    } else if (name.contains('giáo dục') || name.contains('education')) {
      return Icons.school;
    } else if (name.contains('nhà') || name.contains('home')) {
      return Icons.home;
    } else if (name.contains('công việc') || name.contains('work')) {
      return Icons.work;
    } else {
      return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CategoryEntry>>(
      future: ref.watch(categoryDaoProvider).getAllCategories(),
      builder: (context, snapshot) {
        final categories = snapshot.data ?? [];
        final selectedCategory = categories.where((c) => c.id == widget.selectedCategoryId).firstOrNull;
        
        return InkWell(
          onTap: () => _showCategoryBottomSheet(context),
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Danh mục *',
              prefixIcon: selectedCategory != null
                  ? Container(
                      margin: const EdgeInsets.all(8),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(selectedCategory.name),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getCategoryIcon(selectedCategory.name),
                        color: Colors.white,
                        size: 16,
                      ),
                    )
                  : const Icon(Icons.category),
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            child: Text(
              selectedCategory?.name ?? 'Chọn danh mục',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: selectedCategory != null 
                    ? Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}
