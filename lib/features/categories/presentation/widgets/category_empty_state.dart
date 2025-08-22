import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class CategoryEmptyState extends StatelessWidget {
  final VoidCallback onAddCategory;

  const CategoryEmptyState({
    super.key,
    required this.onAddCategory,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.category_outlined,
                size: 60,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Chưa có danh mục nào',
              style: AppTextStyles.pageTitle(context),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Tạo danh mục đầu tiên để bắt đầu phân loại giao dịch của bạn',
              style: AppTextStyles.body(context).copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: onAddCategory,
              icon: const Icon(Icons.add),
              label: const Text('Thêm danh mục đầu tiên'),
            ),
          ],
        ),
      ),
    );
  }
}
