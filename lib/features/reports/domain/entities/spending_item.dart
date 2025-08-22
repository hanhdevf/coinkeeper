import 'package:coinkeeper/features/categories/domain/entities/category.dart';

class SpendingItem {
  const SpendingItem({required this.category, required this.total});

  final CategoryEntity category;
  final double total;
}
