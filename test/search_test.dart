import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/database/daos/item_dao.dart';
import 'package:webpocket/data/models/item_filter.dart';
import 'package:webpocket/data/models/item_type.dart';
import 'package:webpocket/data/models/saved_item.dart';
import 'package:webpocket/data/models/search_query.dart';
import 'package:webpocket/data/models/sort_order.dart';
import 'package:webpocket/data/policy/limit_policy.dart';
import 'package:webpocket/data/repositories/drift_collection_repository.dart';
import 'package:webpocket/data/repositories/drift_item_repository.dart';
import 'package:webpocket/data/repositories/drift_search_history_repository.dart';
import 'package:webpocket/data/repositories/drift_tag_repository.dart';

void main() {
  late AppDatabase db;
  late DriftItemRepository items;
  late DriftCollectionRepository collections;
  late DriftSearchHistoryRepository history;
  late DriftTagRepository tags;
  DateTime now = DateTime.utc(2026, 12, 20, 10);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 20, 10);
    items = DriftItemRepository(
      itemDao: db.itemDao,
      tagDao: db.tagDao,
      collectionDao: db.collectionDao,
      clock: () => now,
      limitPolicy: const AlwaysAllowLimitPolicy(),
    );
    collections = DriftCollectionRepository(
      collectionDao: db.collectionDao,
      clock: () => now,
      limitPolicy: const AlwaysAllowLimitPolicy(),
    );
    history = DriftSearchHistoryRepository(
      historyDao: db.searchHistoryDao,
      clock: () => now,
    );
    tags = DriftTagRepository(tagDao: db.tagDao, clock: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> addCollection(String id, String name, {int at = 1000}) async {
    await db
        .into(db.collections)
        .insert(
          CollectionsCompanion.insert(
            id: id,
            name: name,
            iconKey: 'folder',
            createdAt: at,
            updatedAt: at,
          ),
        );
  }

  Future<void> addTag(String id, String name, {int at = 1000}) async {
    await db
        .into(db.tags)
        .insert(TagsCompanion.insert(id: id, name: name, createdAt: at));
  }

  Future<void> addItem(
    String id, {
    String type = 'article',
    required String title,
    String? url,
    String? source,
    String? description,
    String? collectionId,
    bool isFavorite = false,
    int createdAt = 1000,
    List<String> tagIds = const <String>[],
  }) async {
    await db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: id,
            type: type,
            title: title,
            url: drift.Value<String?>(url),
            source: drift.Value<String?>(source),
            description: drift.Value<String?>(description),
            collectionId: drift.Value<String?>(collectionId),
            isFavorite: drift.Value<bool>(isFavorite),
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

  Future<List<String>> searchIds(
    String raw, {
    ItemFilter filter = const ItemFilter(),
    String? scopeCollectionId,
    ItemSort? sort,
  }) async {
    final List<SavedItem> results = await items
        .search(
          SearchQuery(
            raw,
            filters: filter,
            scopeCollectionId: scopeCollectionId,
            sort: sort,
          ),
        )
        .first;
    return results.map((SavedItem item) => item.id).toList(growable: false);
  }

  Future<List<String>> listIds({
    ItemFilter filter = const ItemFilter(),
    ItemSort sort = ItemSort.newest,
    int? limit,
  }) async {
    final List<SavedItem> results = await items
        .watchAll(filter: filter, sort: sort, limit: limit)
        .first;
    return results.map((SavedItem item) => item.id).toList(growable: false);
  }

  Future<void> seedSearchCorpus() async {
    await addCollection('col-design', 'Design Lab', at: 500);
    await addCollection('col-other', 'Recipes', at: 400);
    await addTag('tag-design', 'Design', at: 100);
    await addTag('tag-flutter', 'Flutter', at: 200);
    await addItem(
      'a',
      type: 'website',
      title: 'Design Systems Guide',
      createdAt: 100,
      source: 'Handbook',
    );
    await addItem(
      'b',
      title: 'Flutter Notes',
      description: 'design tokens in practice',
      createdAt: 300,
      tagIds: <String>['tag-design'],
    );
    await addItem(
      'f',
      type: 'video',
      title: 'Tag Match Item',
      createdAt: 200,
      tagIds: <String>['tag-design'],
    );
    await addItem(
      'c',
      title: 'Cooking',
      source: 'Design Weekly',
      createdAt: 400,
    );
    await addItem(
      'e',
      type: 'image',
      title: 'Collection Match',
      collectionId: 'col-design',
      createdAt: 250,
    );
    await addItem(
      'g',
      type: 'note',
      title: 'Url Match',
      url: 'https://design.example.com/page',
      createdAt: 150,
    );
  }

  group('search', () {
    test(
      'matches title, tag, url, source, description and collection',
      () async {
        await seedSearchCorpus();
        final List<String> ids = await searchIds('design');
        expect(ids, containsAll(<String>['a', 'b', 'c', 'e', 'f', 'g']));
      },
    );

    test('orders title matches first, then tag, then other fields', () async {
      await seedSearchCorpus();
      final List<String> ids = await searchIds('design');
      // Title match first.
      expect(ids.first, 'a');
      // Tag matches next, newest timestamp first (b at 300, f at 200).
      expect(ids.indexOf('b'), lessThan(ids.indexOf('f')));
      expect(ids.indexOf('f'), lessThan(ids.indexOf('c')));
      // Other-field matches last: createdAt DESC (c 400, e 250, g 150).
      final List<String> others = ids
          .where((String id) => <String>{'c', 'e', 'g'}.contains(id))
          .toList();
      expect(others, <String>['c', 'e', 'g']);
    });

    test('every term must match (AND)', () async {
      await seedSearchCorpus();
      expect(await searchIds('design flutter'), <String>['b']);
      expect(await searchIds('flutter cooking'), isEmpty);
    });

    test('is case-insensitive', () async {
      await seedSearchCorpus();
      expect(await searchIds('DESIGN'), await searchIds('design'));
      expect(await searchIds('DeSiGn'), await searchIds('design'));
    });

    test('escapes % _ and backslash in LIKE patterns', () async {
      await addItem('pct', title: '100% coverage');
      await addItem('underscore', title: 'snake_case plan');
      await addItem('slash', title: r'C:\notes');
      await addItem('plain', title: 'plain coverage plan');

      expect(await searchIds('100%'), <String>['pct']);
      expect(await searchIds('coverage'), <String>['pct', 'plain']);
      expect(await searchIds('snake_'), <String>['underscore']);
      expect(await searchIds('_'), <String>['underscore']);
      expect(await searchIds('%'), <String>['pct']);
      expect(await searchIds(r'\'), <String>['slash']);
      expect(await searchIds(r'C:\notes'), <String>['slash']);
    });

    test('empty query returns no results, but filters return items', () async {
      await seedSearchCorpus();
      expect(await searchIds(''), isEmpty);
      expect(await searchIds('   '), isEmpty);
      expect(
        await searchIds(
          '',
          filter: const ItemFilter(collectionId: 'col-design'),
        ),
        <String>['e'],
      );
      expect(await searchIds('', scopeCollectionId: 'col-design'), <String>[
        'e',
      ]);
      expect(
        await searchIds('design', scopeCollectionId: 'col-design'),
        <String>['e'],
      );
    });

    test('explicit sort overrides relevance order', () async {
      await seedSearchCorpus();
      expect(await searchIds('design', sort: ItemSort.oldest), <String>[
        'a',
        'g',
        'f',
        'e',
        'b',
        'c',
      ]);
    });

    test('caps results at 200', () async {
      await db.batch((drift.Batch batch) {
        for (int i = 0; i < 210; i++) {
          batch.insert(
            db.items,
            ItemsCompanion.insert(
              id: 'bulk-$i',
              type: 'note',
              title: 'Bulk note $i',
              createdAt: 1000 + i,
              updatedAt: 1000 + i,
            ),
          );
        }
      });
      final List<String> ids = await searchIds('bulk');
      expect(ids, hasLength(200));
      // Newest first for tied relevance.
      expect(ids.first, 'bulk-209');
    });

    test('applies filters together with search', () async {
      await seedSearchCorpus();
      expect(
        await searchIds(
          'design',
          filter: const ItemFilter(types: <ItemType>{ItemType.article}),
        ),
        <String>['b', 'c'],
      );
      expect(
        await searchIds(
          'design',
          filter: const ItemFilter(collectionId: 'col-design'),
        ),
        <String>['e'],
      );
      expect(
        await searchIds(
          'design',
          filter: const ItemFilter(tagIds: <String>{'tag-flutter'}),
        ),
        isEmpty,
      );
      expect(
        await searchIds(
          'design',
          filter: const ItemFilter(favoritesOnly: true),
        ),
        isEmpty,
      );
    });
  });

  group('filter and sort', () {
    setUp(() async {
      await addCollection('col-b', 'Beta', at: 300);
      await addCollection('col-a', 'alpha', at: 100);
      await addCollection('col-c', 'Gamma', at: 200);
      await addCollection('col-d', 'delta', at: 50);
      await addTag('tag-red', 'Red', at: 100);
      await addTag('tag-blue', 'Blue', at: 200);
      await addItem(
        'i1',
        type: 'website',
        title: 'banana',
        collectionId: 'col-b',
        isFavorite: true,
        createdAt: 1000,
        tagIds: <String>['tag-red'],
      );
      await addItem(
        'i2',
        type: 'video',
        title: 'Apple',
        createdAt: 2000,
        tagIds: <String>['tag-blue', 'tag-red'],
      );
      await addItem(
        'i3',
        type: 'article',
        title: 'cherry',
        collectionId: 'col-a',
        createdAt: 1500,
      );
      await addItem(
        'i4',
        type: 'note',
        title: 'apple',
        collectionId: 'col-b',
        createdAt: 1800,
        tagIds: <String>['tag-red'],
      );
      await addItem(
        'i5',
        type: 'custom',
        title: 'Date',
        collectionId: 'col-d',
        createdAt: 1700,
      );
      await addItem('i6', type: 'custom', title: 'elderberry', createdAt: 1400);
    });

    test('filters by type, favorite, tag, collection and unfiled', () async {
      expect(
        await listIds(
          filter: const ItemFilter(types: <ItemType>{ItemType.article}),
        ),
        <String>['i3'],
      );
      expect(
        await listIds(filter: const ItemFilter(favoritesOnly: true)),
        <String>['i1'],
      );
      expect(
        await listIds(filter: const ItemFilter(tagIds: <String>{'tag-blue'})),
        <String>['i2'],
      );
      expect(
        await listIds(filter: const ItemFilter(tagIds: <String>{'tag-red'})),
        <String>['i2', 'i4', 'i1'],
      );
      expect(
        await listIds(filter: const ItemFilter(collectionId: 'col-a')),
        <String>['i3'],
      );
      expect(
        await listIds(filter: const ItemFilter(unfiledOnly: true)),
        <String>['i2', 'i6'],
      );
      expect(
        await listIds(
          filter: const ItemFilter(
            collectionId: 'col-b',
            types: <ItemType>{ItemType.note},
          ),
        ),
        <String>['i4'],
      );
    });

    test('filters by date saved', () async {
      final int day = 24 * 60 * 60 * 1000;
      final int current = now.millisecondsSinceEpoch;
      await addItem('recent', title: 'Recent', createdAt: current - 1000);
      await addItem('week', title: 'Week', createdAt: current - (3 * day));
      await addItem('month', title: 'Month', createdAt: current - (15 * day));
      await addItem('old', title: 'Old', createdAt: current - (60 * day));

      expect(
        await listIds(
          filter: const ItemFilter(dateSaved: DateSavedFilter.last7Days),
        ),
        <String>['recent', 'week'],
      );
      expect(
        await listIds(
          filter: const ItemFilter(dateSaved: DateSavedFilter.last30Days),
        ),
        <String>['recent', 'week', 'month'],
      );
      expect(
        await listIds(
          filter: const ItemFilter(dateSaved: DateSavedFilter.today),
        ),
        <String>['recent'],
      );
    });

    test('sorts items in SQL: newest, oldest, title A-Z and Z-A', () async {
      final List<String> base = <String>['i2', 'i4', 'i5', 'i3', 'i6', 'i1'];
      expect(await listIds(sort: ItemSort.newest), base);
      expect(await listIds(sort: ItemSort.oldest), base.reversed.toList());
      // Case-insensitive titles, equal titles break on createdAt DESC.
      expect(await listIds(sort: ItemSort.titleAsc), <String>[
        'i2',
        'i4',
        'i1',
        'i3',
        'i5',
        'i6',
      ]);
      expect(await listIds(sort: ItemSort.titleDesc), <String>[
        'i6',
        'i5',
        'i3',
        'i1',
        'i2',
        'i4',
      ]);
      expect(await listIds(limit: 2), <String>['i2', 'i4']);
    });

    test('sorts collections in SQL: name A-Z, newest and most items', () async {
      Future<List<String>> names(CollectionSort sort) async {
        final list = await collections.watchAll(sort: sort).first;
        return list
            .map((summary) => summary.collection.name)
            .toList(growable: false);
      }

      expect(await names(CollectionSort.nameAZ), <String>[
        'alpha',
        'Beta',
        'delta',
        'Gamma',
      ]);
      expect(await names(CollectionSort.newest), <String>[
        'Beta',
        'Gamma',
        'alpha',
        'delta',
      ]);
      // Count ties (alpha/delta = 1) break by name, then id.
      expect(await names(CollectionSort.mostItems), <String>[
        'Beta',
        'alpha',
        'delta',
        'Gamma',
      ]);
    });

    test('top tags order by usage count, then name', () async {
      await addTag('top-a', 'Alpha');
      await addTag('top-b', 'beta');
      await addTag('top-c', 'Gamma');
      await addTag('top-d', 'delta');
      await addItem(
        't1',
        title: 'T1',
        tagIds: <String>['top-a', 'top-b', 'top-d'],
      );
      await addItem(
        't2',
        title: 'T2',
        tagIds: <String>['top-a', 'top-b', 'top-d', 'top-c'],
      );
      await addItem('t3', title: 'T3', tagIds: <String>['top-b', 'top-c']);

      final List<String> top = (await tags.watchTopTags(limit: 5).first)
          .map((tag) => tag.name)
          .toList(growable: false);
      // beta=3, Red=3 (setUp, tie: name), Alpha/delta/Gamma=2 (tie: name).
      expect(top, <String>['beta', 'Red', 'Alpha', 'delta', 'Gamma']);
      expect(await tags.watchTopTags(limit: 2).first, hasLength(2));
    });
  });

  group('search history', () {
    test('records trimmed queries newest first, ignoring blanks', () async {
      await history.record('  design   systems ');
      now = now.add(const Duration(minutes: 1));
      await history.record('flutter');
      await history.record('   ');

      expect(await history.watchRecent().first, <String>[
        'flutter',
        'design systems',
      ]);
    });

    test('dedupes case-insensitively and keeps the newest casing', () async {
      await history.record('Design');
      now = now.add(const Duration(minutes: 1));
      await history.record('reading');
      now = now.add(const Duration(minutes: 1));
      await history.record('design');

      expect(await history.watchRecent().first, <String>['design', 'reading']);
    });

    test('keeps only the newest 10 entries', () async {
      for (int i = 1; i <= 12; i++) {
        now = now.add(const Duration(minutes: 1));
        await history.record('q$i');
      }
      final List<String> recent = await history.watchRecent().first;
      expect(recent, hasLength(10));
      expect(recent.first, 'q12');
      expect(recent.last, 'q3');
      expect(recent, isNot(contains('q1')));
    });

    test('removes one query case-insensitively and clears all', () async {
      await history.record('design');
      now = now.add(const Duration(minutes: 1));
      await history.record('flutter');

      await history.remove('DESIGN');
      expect(await history.watchRecent().first, <String>['flutter']);

      await history.clear();
      expect(await history.watchRecent().first, isEmpty);
    });

    test('LIKE escaping helper escapes wildcard characters', () {
      expect(ItemDao.escapeLikeTerm(r'a%b_c\d'), r'a\%b\_c\\d');
    });
  });
}
