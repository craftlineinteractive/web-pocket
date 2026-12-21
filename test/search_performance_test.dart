import 'package:drift/drift.dart'
    as drift
    show Batch, QueryRow, Value, Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/models/item_filter.dart';
import 'package:webpocket/data/models/item_type.dart';
import 'package:webpocket/data/models/saved_item.dart';
import 'package:webpocket/data/models/search_query.dart';
import 'package:webpocket/data/models/sort_order.dart';
import 'package:webpocket/data/policy/limit_policy.dart';
import 'package:webpocket/data/repositories/drift_collection_repository.dart';
import 'package:webpocket/data/repositories/drift_item_repository.dart';

void main() {
  test('EXPLAIN QUERY PLAN and timings on 5,000 items / 50 collections', () async {
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final DateTime now = DateTime.utc(2026, 12, 20, 10);
    final DriftItemRepository items = DriftItemRepository(
      itemDao: db.itemDao,
      tagDao: db.tagDao,
      collectionDao: db.collectionDao,
      clock: () => now,
      limitPolicy: const AlwaysAllowLimitPolicy(),
    );
    final DriftCollectionRepository collections = DriftCollectionRepository(
      collectionDao: db.collectionDao,
      clock: () => now,
      limitPolicy: const AlwaysAllowLimitPolicy(),
    );

    const int itemCount = 5000;
    const int collectionCount = 50;
    await db.batch((drift.Batch batch) {
      for (int c = 0; c < collectionCount; c++) {
        batch.insert(
          db.collections,
          CollectionsCompanion.insert(
            id: 'col-$c',
            name: 'Collection $c',
            iconKey: 'folder',
            createdAt: 1000 + c,
            updatedAt: 1000 + c,
          ),
        );
      }
      for (int t = 0; t < 100; t++) {
        batch.insert(
          db.tags,
          TagsCompanion.insert(
            id: 'tag-$t',
            name: t == 0 ? 'Design' : 'Tag $t',
            createdAt: 1000 + t,
          ),
        );
      }
      for (int i = 0; i < itemCount; i++) {
        batch.insert(
          db.items,
          ItemsCompanion.insert(
            id: 'item-$i',
            type: ItemType.values[i % ItemType.values.length].name,
            title: i % 40 == 0 ? 'Design item $i' : 'Saved item $i',
            url: drift.Value<String?>('https://example.com/item/$i'),
            source: drift.Value<String?>('Source ${i % 30}'),
            description: drift.Value<String?>(
              i % 25 == 0 ? 'A design note for item $i' : 'Description $i',
            ),
            collectionId: drift.Value<String?>(
              i % 5 == 0 ? null : 'col-${i % collectionCount}',
            ),
            isFavorite: drift.Value<bool>(i % 17 == 0),
            createdAt: 1000000 + i,
            updatedAt: 1000000 + i,
          ),
        );
        if (i % 3 == 0) {
          batch.insert(
            db.itemTags,
            ItemTagsCompanion.insert(
              itemId: 'item-$i',
              tagId: 'tag-${i % 100}',
            ),
          );
        }
      }
    });

    Future<(List<SavedItem>, int)> timed(
      Future<List<SavedItem>> Function() run,
    ) async {
      final Stopwatch watch = Stopwatch()..start();
      final List<SavedItem> result = await run();
      watch.stop();
      return (result, watch.elapsedMilliseconds);
    }

    // Warm up query compilation before measuring.
    await items.search(SearchQuery('design')).first;
    await items.watchAll().first;

    final (List<SavedItem> searchResults, int searchMs) = await timed(
      () => items.search(SearchQuery('design')).first,
    );
    final (List<SavedItem> multiTerm, int multiTermMs) = await timed(
      () => items.search(SearchQuery('design note')).first,
    );
    final (List<SavedItem> filtered, int filterMs) = await timed(
      () => items
          .watchByCollection(
            'col-12',
            filter: const ItemFilter(types: <ItemType>{ItemType.article}),
            sort: ItemSort.titleAsc,
          )
          .first,
    );
    final (List<SavedItem> allRows, int allMs) = await timed(
      () => items.watchAll().first,
    );
    final (List<SavedItem> sortedAll, int sortMs) = await timed(
      () => items.watchAll(sort: ItemSort.titleDesc).first,
    );
    final collectionsList = await collections.watchAll().first;

    // ignore: avoid_print
    print(
      'PERF items=$itemCount collections=${collectionsList.length} '
      'search("design")=${searchMs}ms rows=${searchResults.length} '
      'search("design note")=${multiTermMs}ms rows=${multiTerm.length} '
      'filtered list=${filterMs}ms rows=${filtered.length} '
      'watchAll=${allMs}ms rows=${allRows.length} '
      'sorted watchAll=${sortMs}ms rows=${sortedAll.length}',
    );

    expect(searchResults, isNotEmpty);
    expect(multiTerm, isNotEmpty);
    expect(collectionsList, hasLength(collectionCount));
    expect(multiTermMs, lessThan(100));
    expect(filterMs, lessThan(100));

    // EXPLAIN QUERY PLAN for the SQL shapes Drift generates.
    const String searchSql =
        'EXPLAIN QUERY PLAN SELECT items.*, collections.* FROM items '
        'LEFT OUTER JOIN collections ON collections.id = items.collection_id '
        "WHERE items.title LIKE ? ESCAPE '\\' OR items.url LIKE ? ESCAPE '\\' "
        "OR items.source LIKE ? ESCAPE '\\' OR items.description LIKE ? "
        "ESCAPE '\\' OR collections.name LIKE ? ESCAPE '\\' "
        'OR EXISTS (SELECT 1 FROM item_tags INNER JOIN tags '
        'ON tags.id = item_tags.tag_id WHERE items.id = item_tags.item_id '
        "AND tags.name LIKE ? ESCAPE '\\') "
        'ORDER BY CASE WHEN items.title LIKE ? ESCAPE \'\\\' THEN 0 '
        'ELSE 1 END ASC, items.created_at DESC, items.id ASC LIMIT 200';
    const String sortSql =
        'EXPLAIN QUERY PLAN SELECT items.*, collections.* FROM items '
        'LEFT OUTER JOIN collections ON collections.id = items.collection_id '
        'WHERE items.collection_id = ? '
        'ORDER BY items.title COLLATE NOCASE ASC, items.created_at DESC, '
        'items.id ASC';

    final List<drift.QueryRow> searchPlan = await db
        .customSelect(
          searchSql,
          variables: <drift.Variable<Object>>[
            drift.Variable.withString('%design%'),
            drift.Variable.withString('%design%'),
            drift.Variable.withString('%design%'),
            drift.Variable.withString('%design%'),
            drift.Variable.withString('%design%'),
            drift.Variable.withString('%design%'),
            drift.Variable.withString('%design%'),
          ],
        )
        .get();
    final List<drift.QueryRow> sortPlan = await db
        .customSelect(
          sortSql,
          variables: <drift.Variable<Object>>[
            drift.Variable.withString('col-12'),
          ],
        )
        .get();

    String detail(drift.QueryRow row) => row.read<String>('detail');
    // ignore: avoid_print
    print('EXPLAIN search: ${searchPlan.map(detail).join(' | ')}');
    // ignore: avoid_print
    print('EXPLAIN sort: ${sortPlan.map(detail).join(' | ')}');

    expect(searchPlan, isNotEmpty);
    expect(sortPlan, isNotEmpty);
    expect(sortPlan.map(detail).join(' '), contains('idx_items_collection_id'));
  }, timeout: const Timeout(Duration(minutes: 2)));
}
