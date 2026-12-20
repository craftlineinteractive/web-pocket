import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/data.dart';
import 'package:uuid/uuid.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/domain/domain_exceptions.dart';
import 'package:webpocket/data/models/item_type.dart';
import 'package:webpocket/data/models/new_item.dart';
import 'package:webpocket/data/models/saved_item.dart';
import 'package:webpocket/data/policy/limit_policy.dart';
import 'package:webpocket/data/repositories/drift_collection_repository.dart';
import 'package:webpocket/data/repositories/drift_item_repository.dart';
import 'package:webpocket/data/repositories/drift_tag_repository.dart';

class _DenyPolicy implements LimitPolicy {
  _DenyPolicy({this.items = true});
  final bool items;

  @override
  Future<bool> canAddItem() async => !items;

  @override
  Future<bool> canAddCollection() async => !items;
}

/// Throws on the [failAt]-th `v4()` call to simulate a mid-transaction error.
class _ThrowingUuid extends Uuid {
  _ThrowingUuid(this.failAt);
  final int failAt;
  int calls = 0;

  @override
  String v4({Map<String, dynamic>? options, V4Options? config}) {
    calls += 1;
    if (calls == failAt) throw StateError('injected failure');
    return super.v4(config: config);
  }
}

void main() {
  late AppDatabase db;
  DateTime now = DateTime.utc(2026, 12, 20, 10);
  late DriftItemRepository items;
  late DriftCollectionRepository collections;
  late DriftTagRepository tags;

  DriftItemRepository makeItems({
    LimitPolicy policy = const AlwaysAllowLimitPolicy(),
    Uuid uuid = const Uuid(),
  }) {
    return DriftItemRepository(
      itemDao: db.itemDao,
      tagDao: db.tagDao,
      collectionDao: db.collectionDao,
      clock: () => now,
      limitPolicy: policy,
      uuid: uuid,
    );
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 20, 10);
    items = makeItems();
    collections = DriftCollectionRepository(
      collectionDao: db.collectionDao,
      clock: () => now,
      limitPolicy: const AlwaysAllowLimitPolicy(),
    );
    tags = DriftTagRepository(tagDao: db.tagDao, clock: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  Future<String> addCollection(String name) async {
    final c = await collections.create(name, 'folder');
    return c.id;
  }

  group('item create', () {
    test('creates a link item with tags and collection in one call', () async {
      final String colId = await addCollection('Reading List');
      final SavedItem created = await items.create(
        NewItem(
          type: ItemType.article,
          title: '  Guide  ',
          url: '  HTTPS://Example.com/guide?utm_source=x#top ',
          description: '  Short  ',
          collectionId: colId,
          isFavorite: true,
          tagNames: <String>['Design', 'design', ' Reading '],
        ),
      );

      expect(created.title, 'Guide');
      expect(created.url, 'HTTPS://Example.com/guide?utm_source=x#top');
      expect(created.description, 'Short');
      expect(created.collectionId, colId);
      expect(created.collectionName, 'Reading List');
      expect(created.isFavorite, isTrue);
      expect(
        created.tags.map((t) => t.name),
        unorderedEquals(<String>['Design', 'Reading']),
      );
      expect(created.createdAt, now);
      expect(created.updatedAt, now);

      final List<SavedItem> all = await items.watchAll().first;
      expect(all, hasLength(1));
      expect(all.single.collectionName, 'Reading List');
    });

    test('derives empty link title from the host and persists it', () async {
      final SavedItem created = await items.create(
        const NewItem(
          type: ItemType.website,
          url: 'https://www.example.org/page',
        ),
      );
      expect(created.title, 'example.org');
      final SavedItem? loaded = await items.watchById(created.id).first;
      expect(loaded!.title, 'example.org');
    });

    test('note has no url and requires a title', () async {
      final SavedItem note = await items.create(
        const NewItem(type: ItemType.note, title: 'Idea'),
      );
      expect(note.url, isNull);
      expect(note.type, ItemType.note);

      await expectLater(
        items.create(const NewItem(type: ItemType.note, title: '')),
        throwsA(
          isA<ValidationException>().having((e) => e.field, 'field', 'title'),
        ),
      );
      await expectLater(db.select(db.items).get(), completion(hasLength(1)));
    });

    test('link requires valid http/https url', () async {
      await expectLater(
        items.create(const NewItem(type: ItemType.website, title: 'x')),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.reason,
            'reason',
            'required',
          ),
        ),
      );
      await expectLater(
        items.create(
          const NewItem(
            type: ItemType.website,
            title: 'x',
            url: 'javascript:alert(1)',
          ),
        ),
        throwsA(
          isA<ValidationException>()
              .having((e) => e.field, 'field', 'url')
              .having((e) => e.reason, 'reason', 'unsupportedScheme'),
        ),
      );
      expect(await db.select(db.items).get(), isEmpty);
    });

    test('unknown collection is rejected before any insert', () async {
      await expectLater(
        items.create(
          const NewItem(
            type: ItemType.note,
            title: 'Idea',
            collectionId: 'missing',
          ),
        ),
        throwsA(isA<NotFoundException>()),
      );
      expect(await db.select(db.items).get(), isEmpty);
    });

    test('double submit protection and duplicate URL lookup', () async {
      final SavedItem first = await items.create(
        const NewItem(
          type: ItemType.article,
          title: 'First',
          url: 'https://example.com/post?utm_source=news&id=7',
        ),
      );
      final SavedItem? duplicate = await items.findByNormalizedUrl(
        'HTTPS://EXAMPLE.com/post?id=7&fbclid=abc',
      );
      expect(duplicate?.id, first.id);
      expect(
        await items.findByNormalizedUrl('https://example.com/other'),
        isNull,
      );
      expect(await items.findByNormalizedUrl('not a url'), isNull);
    });
  });

  group('item update and actions', () {
    test(
      'update keeps createdAt, bumps updatedAt, replaces tags and moves',
      () async {
        final String colA = await addCollection('A');
        final String colB = await addCollection('B');
        final SavedItem created = await items.create(
          NewItem(
            type: ItemType.article,
            title: 'Old',
            url: 'https://example.com/old',
            collectionId: colA,
            tagNames: <String>['One'],
          ),
        );

        now = DateTime.utc(2026, 12, 20, 11);
        final SavedItem updated = await items.update(
          ItemUpdate(
            id: created.id,
            title: 'New',
            url: 'https://example.com/new',
            description: 'Desc',
            collectionId: colB,
            isFavorite: true,
            tagNames: <String>['Two', 'Three'],
          ),
        );
        expect(updated.title, 'New');
        expect(updated.url, 'https://example.com/new');
        expect(updated.description, 'Desc');
        expect(updated.collectionId, colB);
        expect(updated.collectionName, 'B');
        expect(updated.isFavorite, isTrue);
        expect(
          updated.tags.map((t) => t.name),
          unorderedEquals(<String>['Two', 'Three']),
        );
        expect(updated.createdAt, created.createdAt);
        expect(updated.updatedAt, now);

        // Old tag is kept (unused tags are not pruned).
        expect(
          (await tags.watchAll().first).map((t) => t.name),
          contains('One'),
        );

        now = DateTime.utc(2026, 12, 20, 12);
        final SavedItem keepTags = await items.update(
          ItemUpdate(
            id: created.id,
            title: 'Newer',
            url: 'https://example.com/newer',
            collectionId: null,
            isFavorite: false,
          ),
        );
        expect(keepTags.url, 'https://example.com/newer');
        expect(keepTags.collectionId, isNull);
        expect(
          keepTags.tags.map((t) => t.name),
          unorderedEquals(<String>['Two', 'Three']),
        );
        expect(keepTags.createdAt, created.createdAt);
        expect(keepTags.updatedAt, now);
      },
    );

    test('update with missing id throws NotFound', () async {
      await expectLater(
        items.update(
          const ItemUpdate(id: 'missing', title: 'x', isFavorite: false),
        ),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('setFavorite, moveToCollection and setTags update rows', () async {
      final String colId = await addCollection('Reading');
      final SavedItem created = await items.create(
        const NewItem(type: ItemType.note, title: 'Idea'),
      );
      expect(created.isFavorite, isFalse);

      now = DateTime.utc(2026, 12, 21, 9);
      await items.setFavorite(created.id, true);
      SavedItem loaded = (await items.watchById(created.id).first)!;
      expect(loaded.isFavorite, isTrue);
      expect(loaded.updatedAt, now);
      expect(loaded.createdAt, created.createdAt);

      now = DateTime.utc(2026, 12, 21, 10);
      await items.moveToCollection(created.id, colId);
      loaded = (await items.watchById(created.id).first)!;
      expect(loaded.collectionId, colId);
      expect(loaded.collectionName, 'Reading');
      expect(loaded.updatedAt, now);

      await items.moveToCollection(created.id, null);
      loaded = (await items.watchById(created.id).first)!;
      expect(loaded.collectionId, isNull);

      now = DateTime.utc(2026, 12, 21, 11);
      await items.setTags(created.id, <String>[' Idea ', 'idea', 'Work']);
      loaded = (await items.watchById(created.id).first)!;
      expect(
        loaded.tags.map((t) => t.name),
        unorderedEquals(<String>['Idea', 'Work']),
      );

      await items.setTags(created.id, <String>[]);
      loaded = (await items.watchById(created.id).first)!;
      expect(loaded.tags, isEmpty);
    });

    test('move to missing collection throws NotFound and keeps row', () async {
      final SavedItem created = await items.create(
        const NewItem(type: ItemType.note, title: 'Idea'),
      );
      await expectLater(
        items.moveToCollection(created.id, 'missing'),
        throwsA(isA<NotFoundException>()),
      );
      final SavedItem loaded = (await items.watchById(created.id).first)!;
      expect(loaded.collectionId, isNull);
    });

    test('delete removes item and its tag links, keeps tags', () async {
      final SavedItem created = await items.create(
        const NewItem(
          type: ItemType.note,
          title: 'Idea',
          tagNames: <String>['Work'],
        ),
      );
      await items.delete(created.id);
      expect(await items.watchById(created.id).first, isNull);
      expect(await items.watchAll().first, isEmpty);
      expect((await tags.watchAll().first).map((t) => t.name), <String>[
        'Work',
      ]);
      await expectLater(
        items.delete(created.id),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('streams emit the new row after a write', () async {
      expect(await items.watchRecent().first, isEmpty);
      await items.create(const NewItem(type: ItemType.note, title: 'First'));
      expect((await items.watchRecent().first).map((i) => i.title), <String>[
        'First',
      ]);
    });
  });

  group('transactions and limits', () {
    test('a failure inside create rolls back tags and item', () async {
      final DriftItemRepository failing = makeItems(uuid: _ThrowingUuid(2));
      await expectLater(
        failing.create(
          const NewItem(
            type: ItemType.note,
            title: 'Idea',
            tagNames: <String>['First', 'Second'],
          ),
        ),
        throwsA(isA<StateError>()),
      );
      expect(await db.select(db.items).get(), isEmpty);
      expect(await db.select(db.tags).get(), isEmpty);
      expect(await db.select(db.itemTags).get(), isEmpty);
    });

    test('a failure inside update rolls back the title change', () async {
      final SavedItem created = await items.create(
        const NewItem(type: ItemType.note, title: 'Old'),
      );
      final DriftItemRepository failing = makeItems(
        policy: _DenyPolicy(items: false),
        uuid: _ThrowingUuid(2),
      );
      await expectLater(
        failing.update(
          ItemUpdate(
            id: created.id,
            title: 'New',
            isFavorite: true,
            tagNames: <String>['A', 'B'],
          ),
        ),
        throwsA(isA<StateError>()),
      );
      final SavedItem? loaded = await items.watchById(created.id).first;
      expect(loaded!.title, 'Old');
      expect(loaded.isFavorite, isFalse);
      expect(loaded.tags, isEmpty);
      expect(await db.select(db.tags).get(), isEmpty);
    });

    test('LimitPolicy denial writes no item and throws LimitReached', () async {
      final DriftItemRepository denied = makeItems(policy: _DenyPolicy());
      await expectLater(
        denied.create(const NewItem(type: ItemType.note, title: 'Idea')),
        throwsA(isA<LimitReachedException>()),
      );
      expect(await db.select(db.items).get(), isEmpty);
      expect(await db.select(db.tags).get(), isEmpty);
    });
  });

  group('collections', () {
    test('create trims name, rejects empty/too long/duplicate', () async {
      final created = await collections.create(
        '  Reading  ',
        'auto_stories',
        description: '  Books  ',
      );
      expect(created.name, 'Reading');
      expect(created.description, 'Books');
      expect(created.createdAt, now);

      await expectLater(
        collections.create('   ', 'folder'),
        throwsA(isA<ValidationException>()),
      );
      await expectLater(
        collections.create('a' * 41, 'folder'),
        throwsA(isA<ValidationException>()),
      );
      await expectLater(
        collections.create('reading', 'folder'),
        throwsA(
          isA<DuplicateException>().having(
            (e) => e.existingId,
            'existingId',
            created.id,
          ),
        ),
      );
      expect(await db.select(db.collections).get(), hasLength(1));
    });

    test('update validates duplicate name except for itself', () async {
      final first = await collections.create('First', 'folder');
      final second = await collections.create('Second', 'folder');

      now = DateTime.utc(2026, 12, 20, 15);
      final updated = await collections.update(
        first.id,
        name: '  First Renamed ',
        iconKey: 'star',
        description: 'Desc',
      );
      expect(updated.name, 'First Renamed');
      expect(updated.iconKey, 'star');
      expect(updated.createdAt, first.createdAt);
      expect(updated.updatedAt, now);

      await expectLater(
        collections.update(second.id, name: 'FIRST RENAMED', iconKey: 'folder'),
        throwsA(isA<DuplicateException>()),
      );
      await expectLater(
        collections.update('missing', name: 'X', iconKey: 'folder'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('delete keeps items, makes them unfiled and keeps tags', () async {
      final col = await collections.create('Reading', 'folder');
      final SavedItem filed = await items.create(
        NewItem(
          type: ItemType.note,
          title: 'Idea',
          collectionId: col.id,
          tagNames: <String>['Work'],
        ),
      );

      await collections.delete(col.id);

      expect(await collections.watchById(col.id).first, isNull);
      final SavedItem? kept = await items.watchById(filed.id).first;
      expect(kept, isNotNull);
      expect(kept!.collectionId, isNull);
      expect(kept.collectionName, isNull);
      expect(kept.tags.map((t) => t.name), <String>['Work']);
      await expectLater(
        collections.delete(col.id),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('LimitPolicy denial writes no collection', () async {
      final DriftCollectionRepository denied = DriftCollectionRepository(
        collectionDao: db.collectionDao,
        clock: () => now,
        limitPolicy: _DenyPolicy(),
      );
      await expectLater(
        denied.create('Reading', 'folder'),
        throwsA(isA<LimitReachedException>()),
      );
      expect(await db.select(db.collections).get(), isEmpty);
    });
  });

  group('tags repository', () {
    test('create is normalized and idempotent case-insensitively', () async {
      final t1 = await tags.create('  Front   End ');
      final t2 = await tags.create('front end');
      expect(t1.name, 'Front End');
      expect(t2.id, t1.id);
      expect(await db.select(db.tags).get(), hasLength(1));
      await expectLater(tags.create('  '), throwsA(isA<ValidationException>()));
    });
  });
}
