import 'package:drift/drift.dart';

/// User-created collections (folders) that group saved items.
///
/// [name] is unique and case-insensitive: the column uses `COLLATE NOCASE`
/// and a unique index enforces it. Timestamps are UTC epoch milliseconds.
@TableIndex(
  name: 'idx_collections_name_unique',
  columns: <Symbol>{#name},
  unique: true,
)
@DataClassName('CollectionRow')
class Collections extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().customConstraint('NOT NULL COLLATE NOCASE')();
  TextColumn get iconKey => text()();
  TextColumn get colorHex => text().nullable()();
  TextColumn get description => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
