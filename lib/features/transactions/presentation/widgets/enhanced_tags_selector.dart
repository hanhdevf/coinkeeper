import 'package:coinkeeper/core/theme/app_palette.dart';
import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class EnhancedTagsSelector extends StatefulWidget {
  const EnhancedTagsSelector({
    super.key,
    required this.selectedTags,
    required this.onTagsChanged,
    this.availableTags = const [
      'Cần thiết',
      'Khẩn cấp',
      'Công việc',
      'Gia đình',
      'Sức khỏe',
      'Giáo dục',
      'Du lịch',
      'Mua sắm',
      'Tiết kiệm',
      'Đầu tư',
    ],
  });

  final List<String> selectedTags;
  final Function(List<String>) onTagsChanged;
  final List<String> availableTags;

  @override
  State<EnhancedTagsSelector> createState() => _EnhancedTagsSelectorState();
}

class _EnhancedTagsSelectorState extends State<EnhancedTagsSelector>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late List<AnimationController> _chipControllers;
  late List<Animation<double>> _chipAnimations;
  
  final TextEditingController _customTagController = TextEditingController();
  bool _showCustomInput = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _chipControllers = List.generate(
      widget.availableTags.length,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      ),
    );

    _chipAnimations = _chipControllers.map((controller) {
      return Tween<double>(begin: 1.0, end: 0.95).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
    }).toList();
  }

  void _toggleTag(String tag, int index) {
    _chipControllers[index].forward().then((_) {
      _chipControllers[index].reverse();
    });

    final newTags = List<String>.from(widget.selectedTags);
    if (newTags.contains(tag)) {
      newTags.remove(tag);
    } else {
      newTags.add(tag);
    }
    widget.onTagsChanged(newTags);
  }

  void _addCustomTag() {
    final customTag = _customTagController.text.trim();
    if (customTag.isNotEmpty && !widget.selectedTags.contains(customTag)) {
      final newTags = List<String>.from(widget.selectedTags);
      newTags.add(customTag);
      widget.onTagsChanged(newTags);
      _customTagController.clear();
      setState(() => _showCustomInput = false);
    }
  }

  Color _getTagColor(String tag) {
    final colors = [
      AppPalette.primary,
      AppPalette.secondary,
      AppPalette.success,
      AppPalette.warning,
      const Color(0xFFE74C3C),
      const Color(0xFF9B59B6),
      const Color(0xFF1ABC9C),
      const Color(0xFFF39C12),
      const Color(0xFF34495E),
      const Color(0xFFE67E22),
    ];
    
    final index = tag.hashCode % colors.length;
    return colors[index.abs()];
  }

  IconData _getTagIcon(String tag) {
    final tagLower = tag.toLowerCase();
    
    if (tagLower.contains('cần thiết') || tagLower.contains('essential')) {
      return Icons.priority_high;
    } else if (tagLower.contains('khẩn cấp') || tagLower.contains('urgent')) {
      return Icons.warning;
    } else if (tagLower.contains('công việc') || tagLower.contains('work')) {
      return Icons.work;
    } else if (tagLower.contains('gia đình') || tagLower.contains('family')) {
      return Icons.family_restroom;
    } else if (tagLower.contains('sức khỏe') || tagLower.contains('health')) {
      return Icons.local_hospital;
    } else if (tagLower.contains('giáo dục') || tagLower.contains('education')) {
      return Icons.school;
    } else if (tagLower.contains('du lịch') || tagLower.contains('travel')) {
      return Icons.flight;
    } else if (tagLower.contains('mua sắm') || tagLower.contains('shopping')) {
      return Icons.shopping_bag;
    } else if (tagLower.contains('tiết kiệm') || tagLower.contains('saving')) {
      return Icons.savings;
    } else if (tagLower.contains('đầu tư') || tagLower.contains('investment')) {
      return Icons.trending_up;
    } else {
      return Icons.label;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Tags',
              style: AppTextStyles.sectionTitle(context).copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const Spacer(),
            if (widget.selectedTags.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppPalette.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${widget.selectedTags.length}',
                  style: AppTextStyles.caption(context).copyWith(
                    color: AppPalette.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Available Tags
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...widget.availableTags.asMap().entries.map((entry) {
              final index = entry.key;
              final tag = entry.value;
              final isSelected = widget.selectedTags.contains(tag);
              final color = _getTagColor(tag);
              
              return AnimatedBuilder(
                animation: _chipAnimations[index],
                builder: (context, child) {
                  return Transform.scale(
                    scale: _chipAnimations[index].value,
                    child: Material(
                      color: isSelected
                          ? color
                          : AppPalette.inputBackground,
                      borderRadius: BorderRadius.circular(20),
                      elevation: isSelected ? 3 : 1,
                      shadowColor: AppPalette.shadow,
                      child: InkWell(
                        onTap: () => _toggleTag(tag, index),
                        borderRadius: BorderRadius.circular(20),
                        splashColor: color.withOpacity(0.1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? color : AppPalette.inputBorder,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getTagIcon(tag),
                                size: 16,
                                color: isSelected ? AppPalette.textOnPrimary : AppPalette.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                tag,
                                style: AppTextStyles.caption(context).copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? AppPalette.textOnPrimary : AppPalette.textPrimary,
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.check_circle,
                                  size: 14,
                                  color: color,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
            
            // Add Custom Tag Button
            Material(
              color: AppPalette.buttonPrimary,
              borderRadius: BorderRadius.circular(20),
              elevation: 2,
              shadowColor: AppPalette.shadow,
              child: InkWell(
                onTap: () => setState(() => _showCustomInput = !_showCustomInput),
                borderRadius: BorderRadius.circular(20),
                splashColor: AppPalette.primaryLight.withOpacity(0.1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _showCustomInput ? Icons.close : Icons.add,
                        size: 16,
                        color: AppPalette.textOnPrimary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _showCustomInput ? 'Hủy' : 'Thêm tag',
                        style: AppTextStyles.caption(context).copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppPalette.textOnPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        
        // Custom Tag Input
        if (_showCustomInput) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customTagController,
                  decoration: InputDecoration(
                    hintText: 'Nhập tag tùy chỉnh...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onSubmitted: (_) => _addCustomTag(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _addCustomTag,
                icon: const Icon(Icons.check),
                style: IconButton.styleFrom(
                  backgroundColor: AppPalette.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
        
        // Selected Tags Summary
        if (widget.selectedTags.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppPalette.primary.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tags đã chọn:',
                  style: AppTextStyles.caption(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: widget.selectedTags.map((tag) {
                    final color = _getTagColor(tag);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: color.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getTagIcon(tag),
                            size: 12,
                            color: color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tag,
                            style: AppTextStyles.caption(context).copyWith(
                              fontSize: 11,
                              color: color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (final controller in _chipControllers) {
      controller.dispose();
    }
    _customTagController.dispose();
    super.dispose();
  }
}
