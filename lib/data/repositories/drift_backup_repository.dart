import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../backup/backup_models.dart';
import '../backup/backup_validation.dart';
import '../database/app_database.dart';
import '../domain/url_normalizer.dart';
import 'backup_repository.dart';

/// Drift-backed [BackupRepository].
///
/// Export reads the tables and writes the documented JSON format. Import
/// runs validation first ([validateBackupJson]) and then writes everything
/// inside one Drift transaction, so a failure leaves the library unchanged.
class DriftBackupRepository implements BackupRepository {
  DriftBackupRepository({
    required AppDatabase database,
    this.uuid = const Uuid(),
    this.debugAfterItemInsert,
  }) : _db = database;

  final AppDatabase _db;
  final Uuid uuid;

  /// Test hook called inside the import transaction after each item insert.
  /// Production code leaves this null.
  final void Function(int insertedCount)? debugAfterItemInsert;

  @override
  Future<String> exportJson({
    required String appVersion,
    DateTime? exportedAt,
  }) async {
    final List<CollectionRow> collections =
        await (_db.select(_db.collections)..orderBy([
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
            .get();
    final List<TagRow> tags =
        await (_db.select(_db.tags)..orderBy([
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
            .get();
    final List<ItemTagRow> links = await _db.select(_db.itemTags).get();
    final List<ItemRow> items =
        await (_db.select(_db.items)..orderBy([
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
            .get();

    final Map<String, String> tagNames = <String, String>{
      for (final TagRow tag in tags) tag.id: tag.name,
    };
    final Map<String, List<String>> namesByItem = <String, List<String>>{};
    for (final ItemTagRow link in links) {
      final String? name = tagNames[link.tagId];
      if (name == null) continue;
      namesByItem.putIfAbsent(link.itemId, () => <String>[]).add(name);
    }

    final Map<String, Object?> root = <String, Object?>{
      'format': kBackupFormat,
      'formatVersion': kBackupFormatVersion,
      'schemaVersion': kBackupSchemaVersion,
      'exportedAt': (exportedAt ?? DateTime.now()).toUtc().toIso8601String(),
      'appVersion': appVersion,
      'collections': <Map<String, Object?>>[
        for (final CollectionRow c in collections)
          <String, Object?>{
            'id': c.id,
            'name': c.name,
            'iconKey': c.iconKey,
            'colorHex': c.colorHex,
            'description': c.description,
            'createdAt': _iso(c.createdAt),
            'updatedAt': _iso(c.updatedAt),
          },
      ],
      'tags': <Map<String, Object?>>[
        for (final TagRow t in tags)
          <String, Object?>{
            'id': t.id,
            'name': t.name,
            'createdAt': _iso(t.createdAt),
          },
      ],
      'items': <Map<String, Object?>>[
        for (final ItemRow i in items)
          <String, Object?>{
            'id': i.id,
            'type': i.type,
            'title': i.title,
            'url': i.url,
            'source': i.source,
            'description': i.description,
            'collectionId': i.collectionId,
            'tagNames': namesByItem[i.id] ?? const <String>[],
            'isFavorite': i.isFavorite,
            'thumbnailKey': i.thumbnailKey,
            'createdAt': _iso(i.createdAt),
            'updatedAt': _iso(i.updatedAt),
          },
      ],
    };
    return jsonEncode(root);
  }

  static String _iso(int millis) =>
      DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true)
          .toIso8601String();

  @override
  Future<BackupImportSummary> importJson(String json) async {
    return importValidated(validateBackupJson(json));
  }

  @override
  Future<BackupImportSummary> importValidated(ValidatedBackup backup) {
    return _db.transaction<BackupImportSummary>(() async {
      final List<CollectionRow> existingCollections =
          await _db.select(_db.collections).get();
      final List<TagRow> existingTags = await _db.select(_db.tags).get();
      final List<ItemRow> existingItems = await _db.select(_db.items).get();

      final Map<String, String> collectionByName = <String, String>{
        for (final CollectionRow c in existingCollections)
          c.name.toLowerCase(): c.id,
      };
      final Set<String> usedCollectionIds = <String>{
        for (final CollectionRow c in existingCollections) c.id,
      };
      final Map<String, String> collectionIdMap = <String, String>{};
      int collectionsCreated = 0;
      for (final BackupCollection c in backup.collections) {
        final String? existing = collectionByName[c.name.toLowerCase()];
        if (existing != null) {
          collectionIdMap[c.id] = existing;
          continue;
        }
        String newId = c.id;
        if (usedCollectionIds.contains(newId)) newId = uuid.v4();
        usedCollectionIds.add(newId);
        collectionByName[c.name.toLowerCase()] = newId;
        await _db.into(_db.collections).insert(
          CollectionsCompanion.insert(
            id: newId,
            name: c.name,
            iconKey: c.iconKey,
            colorHex: Value<String?>(c.colorHex),
            description: Value<String?>(c.description),
            createdAt: c.createdAtMs,
            updatedAt: c.updatedAtMs,
          ),
        );
        collectionIdMap[c.id] = newId;
        collectionsCreated++;
      }

      final Map<String, String> tagByLowerName = <String, String>{
        for (final TagRow t in existingTags) t.name.toLowerCase(): t.id,
      };
      final Set<String> usedTagIds = <String>{
        for (final TagRow t in existingTags) t.id,
      };
      int tagsCreated = 0;
      Future<String> ensureTag(String name) async {
        final String lower = name.toLowerCase();
        final String? existing = tagByLowerName[lower];
        if (existing != null) return existing;
        final String newId = uuid.v4();
        usedTagIds.add(newId);
        tagByLowerName[lower] = newId;
        await _db.into(_db.tags).insert(
          TagsCompanion.insert(
            id: newId,
            name: name,
            createdAt: DateTime.now().toUtc().millisecondsSinceEpoch,
          ),
        );
        tagsCreated++;
        return newId;
      }

      // Pre-insert file tags that are missing from the library, so their ids
      // can be reused when items reference them by name.
      for (final BackupTag t in backup.tags) {
        final String lower = t.name.toLowerCase();
        if (tagByLowerName.containsKey(lower)) continue;
        String newId = t.id;
        if (usedTagIds.contains(newId)) newId = uuid.v4();
        usedTagIds.add(newId);
        tagByLowerName[lower] = newId;
        await _db.into(_db.tags).insert(
          TagsCompanion.insert(
            id: newId,
            name: t.name,
            createdAt: t.createdAtMs,
          ),
        );
        tagsCreated++;
      }

      // Create every tag referenced by an item before the item rows, so the
      // item pass needs no awaits and can insert in one batch.
      for (final BackupItem item in backup.items) {
        for (final String name in item.tagNames) {
          await ensureTag(name);
        }
      }

      final Set<String> existingItemIds = <String>{
        for (final ItemRow i in existingItems) i.id,
      };
      // The database keeps normalized URLs unique. An item whose URL already
      // exists (in the library or earlier in the same file) is a duplicate,
      // not an error: skip it instead of failing the whole transaction.
      final Set<String> existingUrls = <String>{
        for (final ItemRow i in existingItems)
          if (i.normalizedUrl != null) i.normalizedUrl!,
      };
      int skippedDuplicates = 0;
      final List<ItemsCompanion> itemRows = <ItemsCompanion>[];
      final List<ItemTagsCompanion> itemTagRows = <ItemTagsCompanion>[];
      for (final BackupItem item in backup.items) {
        if (existingItemIds.contains(item.id)) {
          skippedDuplicates++;
          continue;
        }
        final String? normalized = item.url == null
            ? null
            : normalizeUrl(item.url!);
        if (normalized != null && existingUrls.contains(normalized)) {
          skippedDuplicates++;
          continue;
        }
        existingItemIds.add(item.id);
        if (normalized != null) existingUrls.add(normalized);
        final String? collectionId = item.collectionId == null
            ? null
            : collectionIdMap[item.collectionId];
        itemRows.add(
          ItemsCompanion.insert(
            id: item.id,
            type: item.type,
            title: item.title,
            url: Value<String?>(item.url),
            normalizedUrl: Value<String?>(normalized),
            source: Value<String?>(item.source),
            description: Value<String?>(item.description),
            collectionId: Value<String?>(collectionId),
            isFavorite: Value<bool>(item.isFavorite),
            createdAt: item.createdAtMs,
            updatedAt: item.updatedAtMs,
            thumbnailKey: Value<String?>(item.thumbnailKey),
          ),
        );
        final Set<String> seenTagIds = <String>{};
        for (final String name in item.tagNames) {
          final String tagId = tagByLowerName[name.toLowerCase()]!;
          if (!seenTagIds.add(tagId)) continue;
          itemTagRows.add(
            ItemTagsCompanion.insert(itemId: item.id, tagId: tagId),
          );
        }
      }

      final int added = itemRows.length;
      if (debugAfterItemInsert == null) {
        await _db.batch((Batch batch) {
          batch.insertAll(_db.items, itemRows);
          if (itemTagRows.isNotEmpty) {
            batch.insertAll(_db.itemTags, itemTagRows);
          }
        });
      } else {
        // Test hook path: insert one item at a time and report progress.
        final Map<String, List<ItemTagsCompanion>> linksByItem =
            <String, List<ItemTagsCompanion>>{};
        for (final ItemTagsCompanion link in itemTagRows) {
          linksByItem
              .putIfAbsent(link.itemId.value, () => <ItemTagsCompanion>[])
              .add(link);
        }
        for (int i = 0; i < itemRows.length; i++) {
          final String itemId = itemRows[i].id.value;
          await _db.into(_db.items).insert(itemRows[i]);
          final List<ItemTagsCompanion> itemLinks =
              linksByItem[itemId] ?? const <ItemTagsCompanion>[];
          if (itemLinks.isNotEmpty) {
            await _db.batch((Batch batch) {
              batch.insertAll(_db.itemTags, itemLinks);
            });
          }
          debugAfterItemInsert!(i + 1);
        }
      }

      return BackupImportSummary(
        added: added,
        skippedDuplicates: skippedDuplicates,
        skippedInvalid: backup.skippedInvalid,
        collectionsCreated: collectionsCreated,
        tagsCreated: tagsCreated,
      );
    });
  }

  @override
  Future<void> deleteAllData() async {
    await _db.transaction(() async {
      await _db.delete(_db.itemTags).go();
      await _db.delete(_db.items).go();
      await _db.delete(_db.tags).go();
      await _db.delete(_db.collections).go();
      await _db.delete(_db.searchHistory).go();
    });
  }
}
