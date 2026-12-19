import 'package:drift/drift.dart';

import 'collections.dart';

/// Saved items. Counts are never stored; they are computed by SQL queries.
///
/// Timestamps are stored as UTC epoch milliseconds.
@TableIndex(name: 'idx_items_collection_id', columns: <Symbol>{#collectionId})
@TableIndex(name: 'idx_items_created_at', columns: <Symbol>{#createdAt})
@TableIndex(name: 'idx_items_type', columns: <Symbol>{#type})
@TableIndex(name: 'idx_items_is_favorite', columns: <Symbol>{#isFavorite})
@TableIndex(name: 'idx_items_normalized_url', columns: <Symbol>{#normalizedUrl})
@DataClassName('ItemRow')
class Items extends Table {
  TextColumn get id => text()();

  /// [ItemType.name] value (website, social, video, image, article, note,
  /// custom).
  TextColumn get type => text()();
  TextColumn get title => text()();
  TextColumn get url => text().nullable()();

  /// Normalized form of [url] for duplicate detection only (never unique:
  /// duplicates are allowed after a warning). Null for items without a URL.
  TextColumn get normalizedUrl => text().nullable()();
  TextColumn get source => text().nullable()();
  TextColumn get description => text().nullable()();

  /// Deleting a collection keeps its items and sets this to null.
  TextColumn get collectionId => text().nullable().references(
    Collections,
    #id,
    onDelete: KeyAction.setNull,
  )();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  TextColumn get thumbnailKey => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
