import '../models/item_type.dart';
import '../models/saved_item.dart';

/// Read access to saved items. Pure Dart (no Flutter imports).
///
/// Write operations arrive in a later batch.
abstract interface class ItemRepository {
  /// Most recently saved items first, newest by `createdAt`.
  Stream<List<SavedItem>> watchRecent({int limit = 3});

  /// All items, newest by `createdAt`.
  Stream<List<SavedItem>> watchAll();

  /// Items filed in [collectionId], newest by `createdAt`.
  Stream<List<SavedItem>> watchByCollection(String collectionId);

  /// One item with its tags and collection name, or `null` when missing.
  Stream<SavedItem?> watchById(String id);

  /// Item count per [ItemType], computed by SQL GROUP BY.
  Stream<Map<ItemType, int>> watchCountByType();
}
