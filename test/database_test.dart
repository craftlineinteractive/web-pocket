import 'package:drift/drift.dart' as drift show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/models/item_type.dart';
import 'package:webpocket/data/policy/limit_policy.dart';
import 'package:webpocket/data/models/saved_item.dart';
import 'package:webpocket/data/repositories/drift_collection_repository.dart';
import 'package:webpocket/data/repositories/drift_item_repository.dart';
import 'package:webpocket/data/repositories/drift_tag_repository.dart';
import 'package:webpocket/data/seed/debug_seed.dart';

void main() {
  late AppDatabase db;
  late DriftItemRepository items;
  late DriftCollectionRepository collections;
  late DriftTagRepository tags;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    items = DriftItemRepository(
      itemDao: db.itemDao,
      tagDao: db.tagDao,
      collectionDao: db.collectionDao,
      clock: () => DateTime.utc(2026, 12, 19, 12),
      limitPolicy: const AlwaysAllowLimitPolicy(),
    );
    collections = DriftCollectionRepository(
      collectionDao: db.collectionDao,
      clock: () => DateTime.utc(2026, 12, 19, 12),
      limitPolicy: const AlwaysAllowLimitPolicy(),
    );
    tags = DriftTagRepository(
      tagDao: db.tagDao,
      clock: () => DateTime.utc(2026, 12, 19, 12),
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertCollection(
    String id, {
    int updatedAt = 1000,
    String? name,
  }) async {
    await db
        .into(db.collections)
        .insert(
          CollectionsCompanion.insert(
            id: id,
            name: name ?? id,
            iconKey: 'folder',
            createdAt: updatedAt,
            updatedAt: updatedAt,
          ),
        );
  }

  Future<void> insertTag(String id, String name, {int createdAt = 1000}) async {
    await db
        .into(db.tags)
        .insert(TagsCompanion.insert(id: id, name: name, createdAt: createdAt));
  }

  Future<void> insertItem(
    String id, {
    String type = 'article',
    String? collectionId,
    int createdAt = 1000,
    List<String> tagIds = const <String>[],
  }) async {
    await db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: id,
            type: type,
            title: 'Title $id',
            collectionId: drift.Value<String?>(collectionId),
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
        );
    for (final String tagId in tagIds) {
      await db
          .into(db.itemTags)
          .insert(ItemTagsCompanion.insert(itemId: id, tagId: tagId));
    }
  }

  group('schema', () {
    test('creates and enables foreign keys', () async {
      final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(row.read<int>('foreign_keys'), 1);
      expect(await db.itemDao.countAll(), 0);
      expect(await db.collectionDao.countAll(), 0);
      expect(await db.tagDao.countAll(), 0);
    });

    test('foreign keys are enforced on insert', () async {
      await expectLater(
        insertItem('item-1', collectionId: 'missing-collection'),
        throwsA(isA<Exception>()),
      );
      await insertItem('item-2');
      await expectLater(
        db
            .into(db.itemTags)
            .insert(
              ItemTagsCompanion.insert(itemId: 'item-2', tagId: 'missing-tag'),
            ),
        throwsA(isA<Exception>()),
      );
    });

    test('deleting a collection sets items.collectionId to null', () async {
      await insertCollection('col-1');
      await insertItem('item-1', collectionId: 'col-1');

      await (db.delete(
        db.collections,
      )..where((t) => t.id.equals('col-1'))).go();

      final ItemRow row = await db.select(db.items).getSingle();
      expect(row.id, 'item-1');
      expect(row.collectionId, isNull);
    });

    test('deleting an item cascades item_tags', () async {
      await insertTag('tag-1', 'Design');
      await insertItem('item-1', tagIds: <String>['tag-1']);
      expect(await db.select(db.itemTags).get(), hasLength(1));

      await (db.delete(db.items)..where((t) => t.id.equals('item-1'))).go();

      expect(await db.select(db.itemTags).get(), isEmpty);
      expect(await db.select(db.tags).get(), hasLength(1));
    });

    test('deleting a tag cascades item_tags', () async {
      await insertTag('tag-1', 'Design');
      await insertItem('item-1', tagIds: <String>['tag-1']);

      await (db.delete(db.tags)..where((t) => t.id.equals('tag-1'))).go();

      expect(await db.select(db.itemTags).get(), isEmpty);
      expect(await db.select(db.items).get(), hasLength(1));
    });

    test('tag names are unique case-insensitively', () async {
      await insertTag('tag-1', 'Design');
      await expectLater(
        insertTag('tag-2', 'design'),
        throwsA(isA<Exception>()),
      );
      await expectLater(
        insertTag('tag-3', 'DESIGN'),
        throwsA(isA<Exception>()),
      );
      expect(await db.tagDao.countAll(), 1);
    });
  });

  group('derived counts', () {
    test(
      'empty database has zero totals, no collections and zero types',
      () async {
        expect(await collections.watchAll().first, isEmpty);
        final totals = await collections.watchTotals().first;
        expect(totals.totalItems, 0);
        expect(totals.totalCollections, 0);
        final Map<ItemType, int> counts = await items.watchCountByType().first;
        for (final ItemType type in ItemType.values) {
          expect(counts[type], 0);
        }
      },
    );

    test('collection with zero items, filed and unfiled items', () async {
      await insertCollection('col-empty', updatedAt: 3000, name: 'Empty');
      await insertCollection('col-full', updatedAt: 2000, name: 'Full');
      await insertItem(
        'item-old',
        type: 'article',
        collectionId: 'col-full',
        createdAt: 100,
      );
      await insertItem(
        'item-new',
        type: 'video',
        collectionId: 'col-full',
        createdAt: 200,
      );
      await insertItem('item-unfiled', type: 'note', createdAt: 300);

      final summaries = await collections.watchAll().first;
      expect(summaries.map((s) => s.collection.id), <String>[
        'col-empty',
        'col-full',
      ]);
      final empty = summaries[0];
      expect(empty.collection.name, 'Empty');
      expect(empty.itemCount, 0);
      expect(empty.previewTypes, isEmpty);
      final full = summaries[1];
      expect(full.itemCount, 2);
      expect(full.previewTypes, <ItemType>[ItemType.video, ItemType.article]);

      final totals = await collections.watchTotals().first;
      expect(totals.totalItems, 3);
      expect(totals.totalCollections, 2);

      final Map<ItemType, int> counts = await items.watchCountByType().first;
      expect(counts[ItemType.article], 1);
      expect(counts[ItemType.video], 1);
      expect(counts[ItemType.note], 1);
      expect(counts[ItemType.website], 0);
    });
  });

  group('item queries', () {
    test('watchRecent orders by createdAt desc and respects limit', () async {
      await insertItem('item-1', createdAt: 100);
      await insertItem('item-2', createdAt: 400);
      await insertItem('item-3', createdAt: 300);
      await insertItem('item-4', createdAt: 200);

      final List<SavedItem> recent = await items.watchRecent(limit: 2).first;
      expect(recent.map((SavedItem i) => i.id), <String>['item-2', 'item-3']);

      final List<SavedItem> all = await items.watchAll().first;
      expect(all.map((SavedItem i) => i.id), <String>[
        'item-2',
        'item-3',
        'item-4',
        'item-1',
      ]);
    });

    test('watchByCollection returns only that collection', () async {
      await insertCollection('col-a');
      await insertCollection('col-b');
      await insertItem('item-a1', collectionId: 'col-a', createdAt: 100);
      await insertItem('item-b1', collectionId: 'col-b', createdAt: 200);
      await insertItem('item-a2', collectionId: 'col-a', createdAt: 300);
      await insertItem('item-unfiled', createdAt: 400);

      final List<SavedItem> inA = await items.watchByCollection('col-a').first;
      expect(inA.map((SavedItem i) => i.id), <String>['item-a2', 'item-a1']);
      expect(await items.watchByCollection('missing').first, isEmpty);
    });

    test('watchById includes tags and collection name', () async {
      await insertCollection('col-a', name: 'Reading List');
      await insertTag('tag-1', 'Design', createdAt: 10);
      await insertTag('tag-2', 'Reading', createdAt: 20);
      await insertItem(
        'item-1',
        collectionId: 'col-a',
        createdAt: 1000,
        tagIds: <String>['tag-2', 'tag-1'],
      );

      final SavedItem? item = await items.watchById('item-1').first;
      expect(item, isNotNull);
      expect(item!.collectionId, 'col-a');
      expect(item.collectionName, 'Reading List');
      expect(item.tags.map((t) => t.name), <String>['Design', 'Reading']);
      expect(item.createdAt.isUtc, isTrue);
      expect(item.createdAt.millisecondsSinceEpoch, 1000);
      expect(await items.watchById('missing').first, isNull);
    });

    test('TagRepository reads all tags and tags for one item', () async {
      await insertTag('tag-1', 'Design', createdAt: 10);
      await insertTag('tag-2', 'Reading', createdAt: 20);
      await insertItem('item-1', tagIds: <String>['tag-2']);

      final all = await tags.watchAll().first;
      expect(all.map((t) => t.name), <String>['Design', 'Reading']);
      final forItem = await tags.watchForItem('item-1').first;
      expect(forItem.map((t) => t.name), <String>['Reading']);
    });
  });

  group('debug seed', () {
    test('seeds once and is idempotent', () async {
      final DateTime now = DateTime.utc(2026, 12, 19, 12);
      expect(await seedSampleDataIfEmpty(db, now: now), isTrue);
      expect(await db.itemDao.countAll(), 30);
      expect(await db.collectionDao.countAll(), 8);
      expect(await db.tagDao.countAll(), 10);

      expect(await seedSampleDataIfEmpty(db, now: now), isFalse);
      expect(await db.itemDao.countAll(), 30);

      final List<SavedItem> recent = await items.watchRecent(limit: 3).first;
      expect(recent.map((SavedItem i) => i.id), <String>[
        'item-01',
        'item-02',
        'item-03',
      ]);
      final SavedItem first =
          await items.watchById('item-01').first as SavedItem;
      expect(first.collectionName, 'Inspiration');
      expect(first.tags.map((t) => t.name), <String>['Design', 'Productivity']);

      final summaries = await collections.watchAll().first;
      expect(summaries.first.collection.id, 'col-reading-list');
      expect(
        summaries
            .firstWhere((s) => s.collection.id == 'col-flutter-notes')
            .itemCount,
        0,
      );
      final totals = await collections.watchTotals().first;
      expect(totals.totalItems, 30);
      expect(totals.totalCollections, 8);
    });
  });
}
