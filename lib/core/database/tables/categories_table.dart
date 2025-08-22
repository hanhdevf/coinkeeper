import 'package:drift/drift.dart';

@DataClassName('CategoryEntry')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  // Material icon codePoint. 0 => use default icon in UI
  IntColumn get iconCode => integer().withDefault(const Constant(0))();
  // ARGB color value. 0 => use theme default color in UI
  IntColumn get colorValue => integer().withDefault(const Constant(0))();
  // Manual sort order for drag-and-drop reordering
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}
