import 'package:uuid/uuid.dart';

import '../../database/app_database.dart';
import '../../database/daos/collection_dao.dart';
import '../../database/daos/tag_dao.dart';
import '../../domain/domain_exceptions.dart';
import '../../mappers/item_mapper.dart';
import '../../mappers/tag_mapper.dart';
import '../../models/saved_item.dart';

/// Shared write helpers for [DriftItemRepository].
///
/// Keeps tag resolution, collection checks and row mapping out of the
/// repository body without changing behavior.
class ItemWriteSupport {
  ItemWriteSupport({
    required TagDao tagDao,
    required CollectionDao collectionDao,
    required this.uuid,
  }) : _tags = tagDao,
       _collections = collectionDao;

  final TagDao _tags;
  final CollectionDao _collections;
  final Uuid uuid;

  Future<List<TagRow>> resolveTags(List<String> names, int nowMs) async {
    final List<TagRow> out = <TagRow>[];
    for (final String name in names) {
      TagRow? row = await _tags.findByName(name);
      if (row == null) {
        row = TagRow(id: uuid.v4(), name: name, createdAt: nowMs);
        await _tags.insertTag(row.toCompanion(false));
      }
      out.add(row);
    }
    return out;
  }

  Future<void> replaceLinks(String itemId, List<TagRow> tags) async {
    await _tags.deleteLinksForItem(itemId);
    await _tags.insertLinks(<ItemTagsCompanion>[
      for (final TagRow tag in tags)
        ItemTagsCompanion.insert(itemId: itemId, tagId: tag.id),
    ]);
  }

  Future<String?> collectionName(String? collectionId) async {
    if (collectionId == null) return null;
    return (await _collections.findById(collectionId))?.name;
  }

  Future<void> requireCollection(String? collectionId) async {
    if (collectionId == null) return;
    if (await _collections.findById(collectionId) == null) {
      throw NotFoundException(collectionId);
    }
  }

  Future<void> touchCollection(String? collectionId, int nowMs) async {
    if (collectionId != null) await _collections.touch(collectionId, nowMs);
  }

  SavedItem saved(ItemRow row, List<TagRow> tags, String? collectionName) {
    return mapItemRow(
      row,
      collectionName: collectionName,
      tags: tags.map(mapTagRow).toList(growable: false),
    );
  }
}
