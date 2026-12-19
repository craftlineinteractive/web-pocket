import '../database/daos/item_dao.dart';
import '../database/daos/tag_dao.dart';
import '../database/streams.dart';
import '../mappers/item_mapper.dart';
import '../mappers/tag_mapper.dart';
import '../models/item_type.dart';
import '../models/saved_item.dart';
import '../models/tag.dart';
import 'item_repository.dart';

/// Drift-backed [ItemRepository].
///
/// Item read models are assembled from two queries per emission: one joined
/// items + collections query and one batched item_tags + tags query. Rows are
/// then matched in Dart, so there is no query per row (no N+1).
class DriftItemRepository implements ItemRepository {
  DriftItemRepository({required ItemDao itemDao, required TagDao tagDao})
    : _items = itemDao,
      _tags = tagDao;

  final ItemDao _items;
  final TagDao _tags;

  Stream<List<SavedItem>> _assemble(
    Stream<List<ItemWithCollectionRow>> itemRows,
  ) {
    return combineLatest2(itemRows, _tags.watchItemTagRows(), (
      List<ItemWithCollectionRow> rows,
      List<ItemTagLinkRow> links,
    ) {
      final Map<String, List<Tag>> tagsByItem = <String, List<Tag>>{};
      for (final ItemTagLinkRow link in links) {
        tagsByItem
            .putIfAbsent(link.itemId, () => <Tag>[])
            .add(mapTagRow(link.tag));
      }
      return rows
          .map((ItemWithCollectionRow row) {
            return mapItemRow(
              row.item,
              collectionName: row.collection?.name,
              tags: tagsByItem[row.item.id] ?? const <Tag>[],
            );
          })
          .toList(growable: false);
    });
  }

  @override
  Stream<List<SavedItem>> watchRecent({int limit = 3}) {
    return _assemble(_items.watchItemRows(limit: limit));
  }

  @override
  Stream<List<SavedItem>> watchAll() {
    return _assemble(_items.watchItemRows());
  }

  @override
  Stream<List<SavedItem>> watchByCollection(String collectionId) {
    return _assemble(_items.watchItemRows(collectionId: collectionId));
  }

  @override
  Stream<SavedItem?> watchById(String id) {
    return combineLatest2<
      ItemWithCollectionRow?,
      List<ItemTagLinkRow>,
      SavedItem?
    >(_items.watchItemRow(id), _tags.watchItemTagRows(itemId: id), (
      ItemWithCollectionRow? row,
      List<ItemTagLinkRow> links,
    ) {
      if (row == null) return null;
      return mapItemRow(
        row.item,
        collectionName: row.collection?.name,
        tags: links
            .map((ItemTagLinkRow link) => mapTagRow(link.tag))
            .toList(growable: false),
      );
    });
  }

  @override
  Stream<Map<ItemType, int>> watchCountByType() {
    return _items.watchCountByType().map((Map<String, int> raw) {
      final Map<ItemType, int> counts = <ItemType, int>{
        for (final ItemType type in ItemType.values) type: 0,
      };
      raw.forEach((String type, int count) {
        counts[parseItemType(type)] = count;
      });
      return counts;
    });
  }
}
