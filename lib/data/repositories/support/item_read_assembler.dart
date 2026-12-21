import '../../database/daos/item_dao.dart';
import '../../database/daos/tag_dao.dart';
import '../../database/streams.dart';
import '../../mappers/item_mapper.dart';
import '../../mappers/tag_mapper.dart';
import '../../models/saved_item.dart';
import '../../models/tag.dart';

/// Combines joined item rows with the batched tag links into read models.
///
/// This is two queries per emission, never one query per row.
Stream<List<SavedItem>> assembleSavedItems(
  Stream<List<ItemWithCollectionRow>> itemRows,
  Stream<List<ItemTagLinkRow>> tagRows,
) {
  return combineLatest2(itemRows, tagRows, (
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
