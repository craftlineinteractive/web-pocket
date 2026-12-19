import 'package:drift/drift.dart';

/// Tags that can be attached to saved items.
///
/// [name] is unique and case-insensitive (`COLLATE NOCASE`), so "Design" and
/// "design" cannot both exist.
@DataClassName('TagRow')
class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name =>
      text().customConstraint('NOT NULL UNIQUE COLLATE NOCASE')();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
