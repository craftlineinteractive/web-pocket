import '../models/item_type.dart';
import '../models/new_item.dart';
import '../models/saved_item.dart';

/// Read and write access to saved items. Pure Dart (no Flutter imports).
///
/// All writes validate in the domain layer, bump `updatedAt`, and run in one
/// transaction when they touch more than one table.
abstract interface class ItemRepository {
  /// Most recently saved items first, newest by `createdAt` (id tie-breaker).
  Stream<List<SavedItem>> watchRecent({int limit = 3});

  /// All items, newest by `createdAt` (id tie-breaker).
  Stream<List<SavedItem>> watchAll();

  /// Items filed in [collectionId], newest by `createdAt`.
  Stream<List<SavedItem>> watchByCollection(String collectionId);

  /// One item with its tags and collection name, or `null` when missing.
  Stream<SavedItem?> watchById(String id);

  /// Item count per [ItemType], computed by SQL GROUP BY.
  Stream<Map<ItemType, int>> watchCountByType();

  /// Validates and inserts a new item with its tags in one transaction.
  Future<SavedItem> create(NewItem item);

  /// Validates and updates an item (and optionally its tags) in one
  /// transaction. `createdAt` never changes; `updatedAt` is bumped.
  Future<SavedItem> update(ItemUpdate update);

  /// Deletes an item (its tag links cascade). Missing id -> NotFoundException.
  Future<void> delete(String id);

  /// Sets the favorite flag and bumps `updatedAt`.
  Future<void> setFavorite(String id, bool isFavorite);

  /// Moves an item to [collectionId] (null = unfiled) and bumps `updatedAt`.
  Future<void> moveToCollection(String id, String? collectionId);

  /// Replaces the item's tag set with [tagNames] (creates missing tags) in one
  /// transaction. Unused tags are kept.
  Future<void> setTags(String id, List<String> tagNames);

  /// Finds an existing item by normalized URL, or `null`. The input is
  /// normalized first; invalid URLs return `null`.
  Future<SavedItem?> findByNormalizedUrl(String url);
}
