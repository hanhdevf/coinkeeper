class CategoryEntity {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.iconCode,
    required this.colorValue,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final int iconCode;
  final int colorValue;
  final int sortOrder;

  CategoryEntity copyWith({
    String? name,
    int? iconCode,
    int? colorValue,
    int? sortOrder,
  }) {
    return CategoryEntity(
      id: id,
      name: name ?? this.name,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
