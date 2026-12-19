import 'package:drift/drift.dart';

/// User-created collections (folders) that group saved items.
///
/// Timestamps are stored as UTC epoch milliseconds.
@DataClassName('CollectionRow')
class Collections extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get iconKey => text()();
  TextColumn get colorHex => text().nullable()();
  TextColumn get description => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
