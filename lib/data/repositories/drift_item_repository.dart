import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../clock.dart';
import '../database/app_database.dart';
import '../database/daos/collection_dao.dart';
import '../database/daos/item_dao.dart';
import '../database/daos/tag_dao.dart';
import '../database/streams.dart';
import '../domain/domain_exceptions.dart';
import '../domain/tag_normalizer.dart';
import '../domain/url_normalizer.dart';
import '../domain/validators.dart';
import '../mappers/item_mapper.dart';
import '../mappers/tag_mapper.dart';
import '../models/item_type.dart';
import '../models/new_item.dart';
import '../models/saved_item.dart';
import '../models/tag.dart';
import '../policy/limit_policy.dart';
import 'item_repository.dart';

/// Drift-backed [ItemRepository] (reads and writes).
///
/// Reads use two queries per emission (joined items + collections, batched
/// item_tags + tags), never one query per row. Writes validate in the domain
/// layer, use the injected [Clock] and [Uuid], and run multi-table writes in
/// a single transaction.
class DriftItemRepository implements ItemRepository {
  DriftItemRepository({
    required ItemDao itemDao,
    required TagDao tagDao,
    required CollectionDao collectionDao,
    required this.clock,
    required this.limitPolicy,
    this.uuid = const Uuid(),
  }) : _items = itemDao,
       _tags = tagDao,
       _collections = collectionDao;

  final ItemDao _items;
  final TagDao _tags;
  final CollectionDao _collections;
  final Clock clock;
  final LimitPolicy limitPolicy;
  final Uuid uuid;

  static bool _requiresUrl(ItemType type) =>
      type != ItemType.note && type != ItemType.custom;

  int _nowMs() => clock().toUtc().millisecondsSinceEpoch;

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
  Stream<List<SavedItem>> watchRecent({int limit = 3}) =>
      _assemble(_items.watchItemRows(limit: limit));

  @override
  Stream<List<SavedItem>> watchAll() => _assemble(_items.watchItemRows());

  @override
  Stream<List<SavedItem>> watchByCollection(String collectionId) =>
      _assemble(_items.watchItemRows(collectionId: collectionId));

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

  // --- Writes ---

  Future<List<TagRow>> _resolveTags(List<String> names, int nowMs) async {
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

  Future<void> _replaceLinks(String itemId, List<TagRow> tags) async {
    await _tags.deleteLinksForItem(itemId);
    await _tags.insertLinks(<ItemTagsCompanion>[
      for (final TagRow tag in tags)
        ItemTagsCompanion.insert(itemId: itemId, tagId: tag.id),
    ]);
  }

  Future<String?> _collectionName(String? collectionId) async {
    if (collectionId == null) return null;
    return (await _collections.findById(collectionId))?.name;
  }

  Future<void> _requireCollection(String? collectionId) async {
    if (collectionId == null) return;
    if (await _collections.findById(collectionId) == null) {
      throw NotFoundException(collectionId);
    }
  }

  Future<void> _touchCollection(String? collectionId, int nowMs) async {
    if (collectionId != null) await _collections.touch(collectionId, nowMs);
  }

  @override
  Future<SavedItem> create(NewItem item) async {
    final String? url = validateUrl(
      item.url,
      required: _requiresUrl(item.type),
    );
    final ResolvedTitle title = validateItemTitle(
      rawTitle: item.title,
      type: item.type,
      rawUrl: url,
    );
    final String? description = validateDescription(item.description);
    final List<String> tagNames = validateTagNames(item.tagNames);
    await _requireCollection(item.collectionId);
    if (!await limitPolicy.canAddItem()) throw const LimitReachedException();

    final int now = _nowMs();
    final String id = uuid.v4();
    final String? normalized = url == null ? null : normalizeUrl(url);

    return _items.attachedDatabase.transaction<SavedItem>(() async {
      final List<TagRow> tagRows = await _resolveTags(tagNames, now);
      final ItemRow row = ItemRow(
        id: id,
        type: item.type.name,
        title: title.title,
        url: url,
        normalizedUrl: normalized,
        source: item.source,
        description: description,
        collectionId: item.collectionId,
        isFavorite: item.isFavorite,
        createdAt: now,
        updatedAt: now,
        thumbnailKey: item.type.name,
      );
      await _items.insertItem(row.toCompanion(false));
      await _tags.insertLinks(<ItemTagsCompanion>[
        for (final TagRow tag in tagRows)
          ItemTagsCompanion.insert(itemId: id, tagId: tag.id),
      ]);
      await _touchCollection(item.collectionId, now);
      return _saved(row, tagRows, await _collectionName(item.collectionId));
    });
  }

  SavedItem _saved(ItemRow row, List<TagRow> tags, String? collectionName) {
    return mapItemRow(
      row,
      collectionName: collectionName,
      tags: tags.map(mapTagRow).toList(growable: false),
    );
  }

  @override
  Future<SavedItem> update(ItemUpdate update) async {
    final ItemRow? existing = await _items.findById(update.id);
    if (existing == null) throw NotFoundException(update.id);
    final ItemType type = parseItemType(existing.type);
    final String? url = validateUrl(update.url, required: _requiresUrl(type));
    final ResolvedTitle title = validateItemTitle(
      rawTitle: update.title,
      type: type,
      rawUrl: url,
    );
    final String? description = validateDescription(update.description);
    final List<String>? tagNames = update.tagNames == null
        ? null
        : validateTagNames(update.tagNames!);
    await _requireCollection(update.collectionId);

    final int now = _nowMs();
    return _items.attachedDatabase.transaction<SavedItem>(() async {
      final ItemRow row = existing.copyWith(
        title: title.title,
        url: Value<String?>(url),
        normalizedUrl: Value<String?>(url == null ? null : normalizeUrl(url)),
        description: Value<String?>(description),
        collectionId: Value<String?>(update.collectionId),
        isFavorite: update.isFavorite,
        updatedAt: now,
      );
      await _items.updateItem(row.id, row.toCompanion(false));
      List<TagRow> tagRows = await _tags.tagsForItem(row.id);
      if (tagNames != null) {
        tagRows = await _resolveTags(tagNames, now);
        await _replaceLinks(row.id, tagRows);
      }
      if (existing.collectionId != update.collectionId) {
        await _touchCollection(existing.collectionId, now);
        await _touchCollection(update.collectionId, now);
      }
      return _saved(row, tagRows, await _collectionName(update.collectionId));
    });
  }

  @override
  Future<void> delete(String id) async {
    final ItemRow? existing = await _items.findById(id);
    if (existing == null) throw NotFoundException(id);
    await _items.attachedDatabase.transaction<void>(() async {
      await _items.deleteItem(id);
      await _touchCollection(existing.collectionId, _nowMs());
    });
  }

  @override
  Future<void> setFavorite(String id, bool isFavorite) async {
    final ItemRow? existing = await _items.findById(id);
    if (existing == null) throw NotFoundException(id);
    await _items.updateItem(
      id,
      ItemsCompanion(
        isFavorite: Value<bool>(isFavorite),
        updatedAt: Value<int>(_nowMs()),
      ),
    );
  }

  @override
  Future<void> moveToCollection(String id, String? collectionId) async {
    final ItemRow? existing = await _items.findById(id);
    if (existing == null) throw NotFoundException(id);
    await _requireCollection(collectionId);
    final int now = _nowMs();
    await _items.attachedDatabase.transaction<void>(() async {
      await _items.updateItem(
        id,
        ItemsCompanion(
          collectionId: Value<String?>(collectionId),
          updatedAt: Value<int>(now),
        ),
      );
      if (existing.collectionId != collectionId) {
        await _touchCollection(existing.collectionId, now);
        await _touchCollection(collectionId, now);
      }
    });
  }

  @override
  Future<void> setTags(String id, List<String> tagNames) async {
    final ItemRow? existing = await _items.findById(id);
    if (existing == null) throw NotFoundException(id);
    final List<String> names = normalizeTagNames(tagNames);
    final int now = _nowMs();
    await _items.attachedDatabase.transaction<void>(() async {
      final List<TagRow> tagRows = await _resolveTags(names, now);
      await _replaceLinks(id, tagRows);
      await _items.updateItem(id, ItemsCompanion(updatedAt: Value<int>(now)));
    });
  }

  @override
  Future<SavedItem?> findByNormalizedUrl(String url) async {
    final String? normalized = normalizeUrl(url);
    if (normalized == null) return null;
    final ItemRow? row = await _items.findByNormalizedUrl(normalized);
    if (row == null) return null;
    return _saved(
      row,
      await _tags.tagsForItem(row.id),
      await _collectionName(row.collectionId),
    );
  }
}
