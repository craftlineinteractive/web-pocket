import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webpocket/data/backup/backup_models.dart';
import 'package:webpocket/data/backup/backup_validation.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/repositories/drift_backup_repository.dart';
import 'package:webpocket/data/seed/debug_seed.dart';

Map<String, Object?> _collection(
  String id,
  String name, {
  String iconKey = 'folder',
}) => <String, Object?>{
  'id': id,
  'name': name,
  'iconKey': iconKey,
  'colorHex': null,
  'description': null,
  'createdAt': '2026-12-01T10:00:00.000Z',
  'updatedAt': '2026-12-01T10:00:00.000Z',
};

Map<String, Object?> _tag(String id, String name) => <String, Object?>{
  'id': id,
  'name': name,
  'createdAt': '2026-12-01T10:00:00.000Z',
};

Map<String, Object?> _item(
  String id, {
  String type = 'article',
  String? title,
  String? url,
  String? collectionId,
  List<String> tagNames = const <String>[],
  String? description,
  bool isFavorite = false,
}) {
  final String? resolvedUrl =
      url ?? ((type == 'note' || type == 'custom') ? null : 'https://example.com/$id');
  return <String, Object?>{
    'id': id,
    'type': type,
    'title': title ?? 'Title $id',
    'url': resolvedUrl,
    'source': null,
    'description': description,
    'collectionId': collectionId,
    'tagNames': tagNames,
    'isFavorite': isFavorite,
    'thumbnailKey': null,
    'createdAt': '2026-12-01T10:00:00.000Z',
    'updatedAt': '2026-12-02T10:00:00.000Z',
  };
}

String _backupJson({
  Object? format = kBackupFormat,
  int formatVersion = kBackupFormatVersion,
  int schemaVersion = kBackupSchemaVersion,
  List<Map<String, Object?>> collections = const <Map<String, Object?>>[],
  List<Map<String, Object?>> tags = const <Map<String, Object?>>[],
  List<Map<String, Object?>> items = const <Map<String, Object?>>[],
}) {
  return jsonEncode(<String, Object?>{
    'format': format,
    'formatVersion': formatVersion,
    'schemaVersion': schemaVersion,
    'exportedAt': '2026-12-20T09:00:00.000Z',
    'appVersion': '0.1.0',
    'collections': collections,
    'tags': tags,
    'items': items,
  });
}

void main() {
  late AppDatabase db;
  late DriftBackupRepository repo;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    repo = DriftBackupRepository(database: db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> countItems() async => (await db.select(db.items).get()).length;
  Future<int> countCollections() async =>
      (await db.select(db.collections).get()).length;
  Future<int> countTags() async => (await db.select(db.tags).get()).length;
  Future<int> countItemTags() async =>
      (await db.select(db.itemTags).get()).length;
  Future<int> countHistory() async =>
      (await db.select(db.searchHistory).get()).length;

  group('validateBackupJson', () {
    test('accepts a valid file and returns typed records', () {
      final ValidatedBackup backup = validateBackupJson(
        _backupJson(
          collections: <Map<String, Object?>>[_collection('c1', 'Reading')],
          tags: <Map<String, Object?>>[_tag('t1', 'Design')],
          items: <Map<String, Object?>>[
            _item(
              'i1',
              collectionId: 'c1',
              tagNames: <String>['Design', 'design'],
            ),
          ],
        ),
      );
      expect(backup.collections.single.name, 'Reading');
      expect(backup.tags.single.name, 'Design');
      expect(backup.items.single.tagNames, <String>['Design']);
      expect(backup.skippedInvalid, 0);
    });

    test('rejects corrupt and truncated JSON', () {
      expect(
        () => validateBackupJson('{"format": "web-pocket-backup"'),
        throwsA(
          isA<BackupException>().having(
            (BackupException e) => e.code,
            'code',
            BackupErrorCode.corrupt,
          ),
        ),
      );
      expect(
        () => validateBackupJson('[]'),
        throwsA(isA<BackupException>()),
      );
    });

    test('rejects wrong format, newer format and newer schema', () {
      BackupErrorCode codeOf(String json) {
        try {
          validateBackupJson(json);
        } on BackupException catch (e) {
          return e.code;
        }
        fail('expected BackupException');
      }

      expect(codeOf(_backupJson(format: 'other-app')), BackupErrorCode.wrongFormat);
      expect(
        codeOf(_backupJson(formatVersion: 2)),
        BackupErrorCode.newerFormat,
      );
      expect(
        codeOf(_backupJson(schemaVersion: 2)),
        BackupErrorCode.newerSchema,
      );
      expect(codeOf(_backupJson(formatVersion: 0)), BackupErrorCode.corrupt);
    });

    test('rejects missing top-level fields', () {
      expect(
        () => validateBackupJson(
          jsonEncode(<String, Object?>{
            'format': kBackupFormat,
            'formatVersion': 1,
            'schemaVersion': 1,
          }),
        ),
        throwsA(
          isA<BackupException>().having(
            (BackupException e) => e.code,
            'code',
            BackupErrorCode.corrupt,
          ),
        ),
      );
    });

    test('skips invalid records and duplicate ids inside the file', () {
      final ValidatedBackup backup = validateBackupJson(
        _backupJson(
          items: <Map<String, Object?>>[
            _item('i1'),
            _item('i1'),
            _item('bad-url', url: 'javascript:alert(1)'),
            <String, Object?>{'id': 'no-type', 'title': 'x'},
            _item('i2', type: 'note', title: 'A note'),
          ],
        ),
      );
      expect(backup.items.map((BackupItem i) => i.id), <String>['i1', 'i2']);
      expect(backup.skippedInvalid, 3);
    });
  });

  group('DriftBackupRepository export and import', () {
    test('round trip keeps items, collections, tags and favorites', () async {
      await seedSampleData(db, now: DateTime.utc(2026, 12, 20, 10));
      final int itemsBefore = await countItems();
      final int collectionsBefore = await countCollections();
      final int tagsBefore = await countTags();
      final int linksBefore = await countItemTags();

      final String json = await repo.exportJson(
        appVersion: '0.1.0',
        exportedAt: DateTime.utc(2026, 12, 22, 12),
      );
      final Map<String, dynamic> root = jsonDecode(json) as Map<String, dynamic>;
      expect(root['format'], kBackupFormat);
      expect(root['formatVersion'], kBackupFormatVersion);
      expect(root['schemaVersion'], kBackupSchemaVersion);
      expect(root['exportedAt'], '2026-12-22T12:00:00.000Z');
      expect(root['appVersion'], '0.1.0');
      expect((root['items'] as List<dynamic>).length, itemsBefore);
      expect(root['searchHistory'], isNull);
      expect(root['settings'], isNull);

      final AppDatabase target = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(target.close);
      final DriftBackupRepository targetRepo = DriftBackupRepository(
        database: target,
      );
      final BackupImportSummary summary = await targetRepo.importJson(json);
      expect(summary.added, itemsBefore);
      expect(summary.skippedDuplicates, 0);
      expect(summary.skippedInvalid, 0);
      expect(summary.collectionsCreated, collectionsBefore);
      expect(summary.tagsCreated, tagsBefore);
      expect((await target.select(target.items).get()).length, itemsBefore);
      expect(
        (await target.select(target.collections).get()).length,
        collectionsBefore,
      );
      expect((await target.select(target.tags).get()).length, tagsBefore);
      expect((await target.select(target.itemTags).get()).length, linksBefore);

      // Exporting the imported library gives the same data.
      final String json2 = await targetRepo.exportJson(
        appVersion: '0.1.0',
        exportedAt: DateTime.utc(2026, 12, 22, 12),
      );
      expect(jsonDecode(json2), jsonDecode(json));
    });

    test('exports an empty library with empty arrays', () async {
      final String json = await repo.exportJson(appVersion: '0.1.0');
      final Map<String, dynamic> root = jsonDecode(json) as Map<String, dynamic>;
      expect(root['format'], kBackupFormat);
      expect(root['collections'], isEmpty);
      expect(root['tags'], isEmpty);
      expect(root['items'], isEmpty);
      final BackupImportSummary summary = await repo.importJson(json);
      expect(summary.added, 0);
      expect(await countItems(), 0);
    });

    test('export, wipe, import restores the exact library', () async {
      await seedSampleData(db, now: DateTime.utc(2026, 12, 20, 10));
      final List<ItemRow> before = await (db.select(db.items)
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();
      final List<CollectionRow> collectionsBefore = await (db.select(
        db.collections,
      )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
      final List<ItemTagRow> linksBefore = await (db.select(db.itemTags)
            ..orderBy([
              (t) => OrderingTerm.asc(t.itemId),
              (t) => OrderingTerm.asc(t.tagId),
            ]))
          .get();
      final String json = await repo.exportJson(appVersion: '0.1.0');

      await repo.deleteAllData();
      expect(await countItems(), 0);
      final BackupImportSummary summary = await repo.importJson(json);
      expect(summary.added, before.length);
      expect(summary.collectionsCreated, collectionsBefore.length);

      final List<ItemRow> after = await (db.select(db.items)
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();
      expect(after.length, before.length);
      for (int i = 0; i < before.length; i++) {
        expect(after[i].id, before[i].id);
        expect(after[i].title, before[i].title);
        expect(after[i].url, before[i].url);
        expect(after[i].type, before[i].type);
        expect(after[i].createdAt, before[i].createdAt);
        expect(after[i].updatedAt, before[i].updatedAt);
        expect(after[i].isFavorite, before[i].isFavorite);
        expect(after[i].collectionId, before[i].collectionId);
        expect(after[i].description, before[i].description);
      }
      final List<ItemTagRow> linksAfter = await (db.select(db.itemTags)
            ..orderBy([
              (t) => OrderingTerm.asc(t.itemId),
              (t) => OrderingTerm.asc(t.tagId),
            ]))
          .get();
      expect(linksAfter.length, linksBefore.length);
      for (int i = 0; i < linksBefore.length; i++) {
        expect(linksAfter[i].itemId, linksBefore[i].itemId);
        expect(linksAfter[i].tagId, linksBefore[i].tagId);
      }
    });

    test('merge into the same library is idempotent', () async {
      await seedSampleData(db, now: DateTime.utc(2026, 12, 20, 10));
      final int itemsBefore = await countItems();
      final String json = await repo.exportJson(appVersion: '0.1.0');

      final BackupImportSummary summary = await repo.importJson(json);
      expect(summary.added, 0);
      expect(summary.skippedDuplicates, itemsBefore);
      expect(summary.collectionsCreated, 0);
      expect(summary.tagsCreated, 0);
      expect(await countItems(), itemsBefore);
    });

    test('matches collections by case-insensitive name and reuses tags', () async {
      await db
          .into(db.collections)
          .insert(
            CollectionsCompanion.insert(
              id: 'existing-col',
              name: 'Reading List',
              iconKey: 'folder',
              createdAt: 1,
              updatedAt: 1,
            ),
          );
      await db
          .into(db.tags)
          .insert(
            TagsCompanion.insert(id: 'existing-tag', name: 'Design', createdAt: 1),
          );
      final BackupImportSummary summary = await repo.importJson(
        _backupJson(
          collections: <Map<String, Object?>>[_collection('file-col', 'reading list')],
          tags: <Map<String, Object?>>[_tag('file-tag', 'design')],
          items: <Map<String, Object?>>[
            _item('i1', collectionId: 'file-col', tagNames: <String>['DESIGN']),
          ],
        ),
      );
      expect(summary.added, 1);
      expect(summary.collectionsCreated, 0);
      expect(summary.tagsCreated, 0);
      final ItemRow item = await (db.select(db.items)..where((t) => t.id.equals('i1'))).getSingle();
      expect(item.collectionId, 'existing-col');
      final ItemTagRow link = (await db.select(db.itemTags).get()).single;
      expect(link.tagId, 'existing-tag');
    });

    test('missing collection reference becomes unfiled', () async {
      final BackupImportSummary summary = await repo.importJson(
        _backupJson(
          items: <Map<String, Object?>>[
            _item('i1', collectionId: 'does-not-exist'),
          ],
        ),
      );
      expect(summary.added, 1);
      final ItemRow item = (await db.select(db.items).get()).single;
      expect(item.collectionId, isNull);
      expect(await countCollections(), 0);
    });

    test('duplicate URL with a new id is skipped, not a failure', () async {
      await repo.importJson(
        _backupJson(items: <Map<String, Object?>>[_item('i1', url: 'https://example.com/same')]),
      );
      final BackupImportSummary summary = await repo.importJson(
        _backupJson(
          items: <Map<String, Object?>>[
            _item('i2', url: 'https://example.com/same'),
            _item('i3', url: 'https://example.com/other'),
          ],
        ),
      );
      expect(summary.added, 1);
      expect(summary.skippedDuplicates, 1);
      expect(await countItems(), 2);
    });

    test('collection id collision with a different name gets a new id', () async {
      await db
          .into(db.collections)
          .insert(
            CollectionsCompanion.insert(
              id: 'c1',
              name: 'Existing',
              iconKey: 'folder',
              createdAt: 1,
              updatedAt: 1,
            ),
          );
      final BackupImportSummary summary = await repo.importJson(
        _backupJson(
          collections: <Map<String, Object?>>[_collection('c1', 'Different')],
          items: <Map<String, Object?>>[_item('i1', collectionId: 'c1')],
        ),
      );
      expect(summary.collectionsCreated, 1);
      final ItemRow item = (await db.select(db.items).get()).single;
      expect(item.collectionId, isNotNull);
      expect(item.collectionId, isNot('c1'));
      expect(await countCollections(), 2);
    });

    test('newer or corrupt files write nothing', () async {
      await expectLater(
        repo.importJson(_backupJson(formatVersion: 2)),
        throwsA(isA<BackupException>()),
      );
      await expectLater(
        repo.importJson('{broken'),
        throwsA(isA<BackupException>()),
      );
      expect(await countItems(), 0);
    });

    test('transaction rollback leaves the library unchanged on failure', () async {
      await seedSampleData(db, now: DateTime.utc(2026, 12, 20, 10));
      final int itemsBefore = await countItems();
      final int collectionsBefore = await countCollections();
      final int tagsBefore = await countTags();
      final DriftBackupRepository failing = DriftBackupRepository(
        database: db,
        debugAfterItemInsert: (int inserted) {
          if (inserted == 2) throw StateError('simulated failure');
        },
      );
      final String json = _backupJson(
        collections: <Map<String, Object?>>[_collection('new-col', 'New Col')],
        tags: <Map<String, Object?>>[_tag('new-tag', 'NewTag')],
        items: <Map<String, Object?>>[
          _item('n1', collectionId: 'new-col', tagNames: <String>['NewTag']),
          _item('n2'),
          _item('n3'),
        ],
      );
      await expectLater(failing.importJson(json), throwsStateError);
      expect(await countItems(), itemsBefore);
      expect(await countCollections(), collectionsBefore);
      expect(await countTags(), tagsBefore);
      final List<ItemRow> items = await db.select(db.items).get();
      expect(items.any((ItemRow i) => i.id == 'n1'), isFalse);
    });

    test('imports 5000 items in under 2 seconds', () async {
      final List<Map<String, Object?>> items = <Map<String, Object?>>[
        for (int i = 0; i < 5000; i++)
          _item('p$i', tagNames: <String>['Tag ${i % 10}']),
      ];
      final String json = _backupJson(
        tags: <Map<String, Object?>>[
          for (int i = 0; i < 10; i++) _tag('t$i', 'Tag $i'),
        ],
        items: items,
      );
      final Stopwatch watch = Stopwatch()..start();
      final BackupImportSummary summary = await repo.importJson(json);
      watch.stop();
      expect(summary.added, 5000);
      expect(summary.tagsCreated, 10);
      expect(await countItems(), 5000);
      expect(
        watch.elapsedMilliseconds,
        lessThan(2000),
        reason: 'import took ${watch.elapsedMilliseconds} ms',
      );
    });

    test('deleteAllData clears all tables in one transaction', () async {
      await seedSampleData(db, now: DateTime.utc(2026, 12, 20, 10));
      await db
          .into(db.searchHistory)
          .insert(
            SearchHistoryCompanion.insert(query: 'design', lastUsedAt: 1),
          );
      expect(await countItems(), greaterThan(0));
      expect(await countHistory(), 1);

      await repo.deleteAllData();
      expect(await countItems(), 0);
      expect(await countCollections(), 0);
      expect(await countTags(), 0);
      expect(await countItemTags(), 0);
      expect(await countHistory(), 0);

      // The library accepts new data after a wipe.
      await repo.importJson(_backupJson(items: <Map<String, Object?>>[_item('i1')]));
      expect(await countItems(), 1);
      expect((await db.select(db.items).getSingle()).collectionId, isNull);
    });
  });
}
