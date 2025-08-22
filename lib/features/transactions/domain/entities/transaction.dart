import 'package:coinkeeper/features/categories/domain/entities/category.dart';

class TransactionEntity {
  const TransactionEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.isExpense,
    required this.date,
    required this.category,
    this.description,
    this.paymentMethod,
    this.location,
    this.imagePath,
    this.tags,
    this.isRecurring = false,
  });

  final int id;
  final String title;
  final double amount;
  final bool isExpense;
  final DateTime date;
  final CategoryEntity category;

  // Enhanced fields
  final String? description;
  final String? paymentMethod;
  final String? location;
  final String? imagePath;
  final List<String>? tags; // Will be parsed from JSON string
  final bool isRecurring;

  // Helper method to get tags as string for database
  String? get tagsAsJson {
    if (tags == null || tags!.isEmpty) return null;
    return tags!.join(','); // Simple comma-separated for now
  }

  // Helper method to parse tags from string
  static List<String>? parseTagsFromString(String? tagsString) {
    if (tagsString == null || tagsString.isEmpty) return null;
    return tagsString.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }
}
