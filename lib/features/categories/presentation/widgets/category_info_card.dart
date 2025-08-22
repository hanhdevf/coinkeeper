import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class CategoryInfoCard extends StatelessWidget {
  const CategoryInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 8.0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Kéo thả để sắp xếp lại thứ tự danh mục',
                  style: AppTextStyles.caption(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
