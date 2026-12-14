import '../models/collection.dart';
import '../models/item_type.dart';
import '../models/saved_item.dart';
import '../models/tag.dart';

/// Everything a screen needs in one object, with counts derived from the items.
///
/// Counts are never stored in JSON: they are computed here so the mockup's
/// "12 vs 18 vs 14" contradiction cannot recur (MOCKUP.md section 9 item 3).
class LibrarySnapshot {
  const LibrarySnapshot({
    required this.items,
    required this.collections,
    required this.tags,
  });

  final List<SavedItem> items;
  final List<Collection> collections;
  final List<Tag> tags;

  /// Total number of saved items.
  int get itemCount => items.length;

  /// Items in a collection, counted by `collectionId`.
  int countInCollection(String collectionId) =>
      items.where((SavedItem i) => i.collectionId == collectionId).length;

  /// Items of a given type, counted by `type`.
  int countOfType(ItemType type) =>
      items.where((SavedItem i) => i.type == type).length;

  /// Items that belong to no collection.
  int get unfiledCount =>
      items.where((SavedItem i) => i.collectionId == null).length;

  /// Tags resolved from ids, used by cards that show tag chips.
  List<Tag> tagsFor(SavedItem item) => tags
      .where((Tag t) => item.tagIds.contains(t.id))
      .toList(growable: false);

  /// Most recent items first, using the dummy preformatted label ordering as-is
  /// (the JSON is already authored newest-first).
  List<SavedItem> get recentItems => items;

  /// Collections in JSON order.
  List<Collection> get orderedCollections => collections;

  /// First [count] collections, for the S01 preview grid.
  List<Collection> previewCollections({int count = 2}) =>
      collections.take(count).toList(growable: false);

  /// First [count] items, for the S01 "Recently Saved" list.
  List<SavedItem> previewItems({int count = 3}) =>
      items.take(count).toList(growable: false);

  /// Items filtered by a content type, or all items when [type] is null.
  List<SavedItem> itemsOfType(ItemType? type) =>
      type == null
          ? items
          : items.where((SavedItem i) => i.type == type).toList(growable: false);

  /// Finds a collection by [collectionId], or returns `null`.
  Collection? collectionById(String? collectionId) {
    if (collectionId == null) return null;
    for (final Collection c in collections) {
      if (c.id == collectionId) return c;
    }
    return null;
  }

  /// Finds a saved item by [itemId], or returns `null`.
  SavedItem? itemById(String itemId) {
    for (final SavedItem item in items) {
      if (item.id == itemId) return item;
    }
    return null;
  }

  /// All items belonging to [collectionId], preserving newest-first order.
  List<SavedItem> itemsInCollection(String collectionId) => items
      .where((SavedItem i) => i.collectionId == collectionId)
      .toList(growable: false);

  /// Up to [count] items in [collectionId] for collection card cover previews.
  List<SavedItem> previewItemsInCollection(String collectionId, {int count = 2}) =>
      itemsInCollection(collectionId).take(count).toList(growable: false);
}
