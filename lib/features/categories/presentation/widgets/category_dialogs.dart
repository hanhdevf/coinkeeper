import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/categories/presentation/notifiers/category_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoryDialogs {
  static Future<void> showAddDialog(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CategoryFormBottomSheet(
        title: 'Thêm danh mục',
        onSave: (name, iconCode, colorValue) async {
          await ref.read(categoryNotifierProvider.notifier).add(
            name: name,
            iconCode: iconCode,
            colorValue: colorValue,
          );
        },
      ),
    );
  }

  static Future<void> showEditDialog(
    BuildContext context,
    WidgetRef ref,
    CategoryEntity category,
  ) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CategoryFormBottomSheet(
        title: 'Chỉnh sửa danh mục',
        initialName: category.name,
        initialIconCode: category.iconCode == 0 ? Icons.label.codePoint : category.iconCode,
        initialColorValue: category.colorValue == 0
            ? null // Let the widget handle default color in didChangeDependencies
            : category.colorValue,
        onSave: (name, iconCode, colorValue) async {
          await ref.read(categoryNotifierProvider.notifier).update(
            id: category.id,
            name: name,
            iconCode: iconCode,
            colorValue: colorValue,
          );
        },
      ),
    );
  }

  static Future<void> showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    CategoryEntity category,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa danh mục "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (result == true) {
      await ref.read(categoryNotifierProvider.notifier).delete(category.id);
    }
  }
}

class CategoryFormBottomSheet extends StatefulWidget {
  final String title;
  final String? initialName;
  final int? initialIconCode;
  final int? initialColorValue;
  final Future<void> Function(String name, int iconCode, int colorValue) onSave;

  const CategoryFormBottomSheet({
    super.key,
    required this.title,
    required this.onSave,
    this.initialName,
    this.initialIconCode,
    this.initialColorValue,
  });

  @override
  State<CategoryFormBottomSheet> createState() => _CategoryFormBottomSheetState();
}

class _CategoryFormBottomSheetState extends State<CategoryFormBottomSheet> {
  late final TextEditingController _nameController;
  late int _selectedIcon;
  late Color _selectedColor;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _selectedIcon = widget.initialIconCode ?? Icons.label.codePoint;
    // Don't access Theme.of(context) in initState - will be set in didChangeDependencies
    _selectedColor = widget.initialColorValue != null
        ? Color(widget.initialColorValue!)
        : Colors.blue; // Default fallback color
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Set default color from theme if not provided
    if (widget.initialColorValue == null) {
      _selectedColor = Theme.of(context).colorScheme.primary;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Title
              Text(
                widget.title,
                style: AppTextStyles.pageTitle(context),
              ),
              const SizedBox(height: 24),
              // Name field
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Tên danh mục',
                  hintText: 'Nhập tên danh mục',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.label_outline),
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _handleSave(),
              ),
              const SizedBox(height: 24),
              // Icon and color selection
              Text(
                'Tùy chỉnh',
                style: AppTextStyles.sectionTitle(context),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  // Icon picker
                  Expanded(
                    child: _buildIconPicker(context),
                  ),
                  const SizedBox(width: 16),
                  // Color picker
                  Expanded(
                    child: _buildColorPicker(context),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                      child: const Text('Hủy'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isLoading ? null : _handleSave,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Lưu'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconPicker(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => _showIconPicker(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _selectedColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _selectedColor.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                IconData(
                  _selectedIcon,
                  fontFamily: Icons.label.fontFamily,
                  fontPackage: Icons.label.fontPackage,
                ),
                color: _selectedColor,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Biểu tượng',
              style: AppTextStyles.caption(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorPicker(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => _showColorPicker(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _selectedColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: colorScheme.outline,
                  width: 2,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Màu sắc',
              style: AppTextStyles.caption(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSave() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên danh mục')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await widget.onSave(name, _selectedIcon, _selectedColor.toARGB32());
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã lưu danh mục thành công')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _showIconPicker(BuildContext context) async {
    const options = [
      Icons.label,
      Icons.fastfood,
      Icons.directions_car,
      Icons.movie,
      Icons.shopping_bag,
      Icons.home,
      Icons.savings,
      Icons.medical_services,
      Icons.school,
      Icons.sports_esports,
      Icons.flight,
      Icons.pets,
    ];

    final result = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Chọn biểu tượng',
              style: AppTextStyles.sectionTitle(context),
            ),
            const SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: options.length,
              itemBuilder: (context, index) {
                final icon = options[index];
                final isSelected = icon.codePoint == _selectedIcon;

                return InkWell(
                  onTap: () => Navigator.of(context).pop(icon.codePoint),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _selectedColor.withValues(alpha: 0.1)
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? _selectedColor
                            : Theme.of(context).colorScheme.outline,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: 32,
                      color: isSelected
                          ? _selectedColor
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() => _selectedIcon = result);
    }
  }

  Future<void> _showColorPicker(BuildContext context) async {
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.brown,
      Colors.pink,
      Colors.indigo,
      Colors.cyan,
      Colors.amber,
      Colors.deepOrange,
    ];

    final result = await showModalBottomSheet<Color>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Chọn màu sắc',
              style: AppTextStyles.sectionTitle(context),
            ),
            const SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: colors.length,
              itemBuilder: (context, index) {
                final color = colors[index];
                final isSelected = color.toARGB32() == _selectedColor.toARGB32();

                return InkWell(
                  onTap: () => Navigator.of(context).pop(color),
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).colorScheme.onSurface
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check,
                            color: color.computeLuminance() > 0.5
                                ? Colors.black
                                : Colors.white,
                          )
                        : null,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() => _selectedColor = result);
    }
  }
}
