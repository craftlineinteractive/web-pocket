import 'package:drift/drift.dart';

import '../../models/item_filter.dart';
import '../../models/sort_order.dart';
import '../app_database.dart';
import '../tables/collections.dart';
import '../tables/item_tags.dart';
import '../tables/items.dart';
import '../tables/tags.dart';

part 'item_dao.g.dart';

/// An item row joined with its collection row (nullable).
class ItemWithCollectionRow {
  const ItemWithCollectionRow({required this.item, this.collection});

  final ItemRow item;
  final CollectionRow? collection;
}

/// Drift data access for saved items.
///
/// Filtering, sorting and searching all run in SQL. Relevance ordering uses a
/// SQL `CASE` expression: title match first, then tag match, then other
/// fields; ties sort by `created_at DESC`, then `id ASC`.
@DriftAccessor(tables: <Type>[Items, Collections, Tags, ItemTags])
class ItemDao extends DatabaseAccessor<AppDatabase> with _$ItemDaoMixin {
  ItemDao(super.db);

  JoinedSelectStatement<HasResultSet, dynamic> _baseItemQuery() {
    return select(items).join(<Join<HasResultSet, dynamic>>[
      leftOuterJoin(collections, collections.id.equalsExp(items.collectionId)),
    ]);
  }

  ItemWithCollectionRow _mapRow(TypedResult row) {
    return ItemWithCollectionRow(
      item: row.readTable(items),
      collection: row.readTableOrNull(collections),
    );
  }

  static const String _likeEscape = r'\';

  /// Escapes `%`, `_` and the escape character itself for `LIKE ... ESCAPE`.
  static String escapeLikeTerm(String term) {
    return term
        .replaceAll(_likeEscape, '$_likeEscape$_likeEscape')
        .replaceAll('%', '$_likeEscape%')
        .replaceAll('_', '${_likeEscape}_');
  }

  String _containsPattern(String term) => '%${escapeLikeTerm(term)}%';

  Expression<bool> _like(Expression<String> column, String pattern) =>
      column.like(pattern, escapeChar: _likeEscape);

  Expression<bool> _hasAnyTag(Set<String> tagIds) {
    final JoinedSelectStatement<HasResultSet, void> sub = selectOnly(itemTags)
      ..addColumns(<Expression<Object>>[itemTags.itemId]);
    sub.where(itemTags.tagId.isIn(tagIds));
    return items.id.isInQuery(sub);
  }

  Expression<bool> _hasTagMatching(String pattern) {
    final JoinedSelectStatement<HasResultSet, void> sub = selectOnly(itemTags)
      ..addColumns(<Expression<Object>>[itemTags.itemId]);
    sub.join(<Join<HasResultSet, dynamic>>[
      innerJoin(tags, tags.id.equalsExp(itemTags.tagId)),
    ]);
    sub.where(items.id.equalsExp(itemTags.itemId) & _like(tags.name, pattern));
    return existsQuery(sub);
  }

  void _applyFilter(
    JoinedSelectStatement<HasResultSet, dynamic> query, {
    required ItemFilter filter,
    int? createdAfterMs,
    String? legacyCollectionId,
  }) {
    final String? collectionId = filter.collectionId ?? legacyCollectionId;
    if (filter.types.isNotEmpty) {
      query.where(
        items.type.isIn(
          filter.types.map((type) => type.name).toList(growable: false),
        ),
      );
    }
    if (filter.favoritesOnly) {
      query.where(items.isFavorite.equals(true));
    }
    if (collectionId != null) {
      query.where(items.collectionId.equals(collectionId));
    }
    if (filter.unfiledOnly) {
      query.where(items.collectionId.isNull());
    }
    if (filter.tagIds.isNotEmpty) {
      query.where(_hasAnyTag(filter.tagIds));
    }
    if (createdAfterMs != null) {
      query.where(items.createdAt.isBiggerOrEqualValue(createdAfterMs));
    }
  }

  List<OrderingTerm> _itemOrdering(ItemSort sort) {
    final CustomExpression<String> titleNoCase = const CustomExpression<String>(
      'items.title COLLATE NOCASE',
    );
    switch (sort) {
      case ItemSort.newest:
        return <OrderingTerm>[
          OrderingTerm.desc(items.createdAt),
          OrderingTerm.asc(items.id),
        ];
      case ItemSort.oldest:
        return <OrderingTerm>[
          OrderingTerm.asc(items.createdAt),
          OrderingTerm.asc(items.id),
        ];
      case ItemSort.titleAsc:
        return <OrderingTerm>[
          OrderingTerm(expression: titleNoCase),
          OrderingTerm.desc(items.createdAt),
          OrderingTerm.asc(items.id),
        ];
      case ItemSort.titleDesc:
        return <OrderingTerm>[
          OrderingTerm(expression: titleNoCase, mode: OrderingMode.desc),
          OrderingTerm.desc(items.createdAt),
          OrderingTerm.asc(items.id),
        ];
    }
  }

  /// Items joined with their collection row (for the collection name),
  /// optionally filtered, sorted and limited in SQL. Emits again whenever
  /// items, tags or collections change.
  Stream<List<ItemWithCollectionRow>> watchItemRows({
    String? collectionId,
    int? limit,
    ItemFilter filter = const ItemFilter(),
    ItemSort sort = ItemSort.newest,
    int? createdAfterMs,
  }) {
    final JoinedSelectStatement<HasResultSet, dynamic> query = _baseItemQuery();
    _applyFilter(
      query,
      filter: filter,
      createdAfterMs: createdAfterMs,
      legacyCollectionId: collectionId,
    );
    query.orderBy(_itemOrdering(sort));
    if (limit != null) {
      query.limit(limit);
    }
    return query.watch().map((List<TypedResult> rows) {
      return rows.map(_mapRow).toList(growable: false);
    });
  }

  /// Full-text search over title, url, source, description, tag names and
  /// collection names. Every term must match (AND). Results order by relevance
  /// (title, then tag, then other fields), then newest, then id, and are
  /// capped at [limit] rows.
  Stream<List<ItemWithCollectionRow>> watchSearchRows({
    required List<String> terms,
    required int limit,
    ItemFilter filter = const ItemFilter(),
    ItemSort? sort,
    int? createdAfterMs,
  }) {
    if (terms.isEmpty) {
      return Stream<List<ItemWithCollectionRow>>.value(
        const <ItemWithCollectionRow>[],
      );
    }
    final JoinedSelectStatement<HasResultSet, dynamic> query = _baseItemQuery();
    _applyFilter(query, filter: filter, createdAfterMs: createdAfterMs);

    Expression<bool>? anyTitleMatch;
    Expression<bool>? anyTagMatch;
    for (final String term in terms) {
      final String pattern = _containsPattern(term);
      final Expression<bool> titleMatch = _like(items.title, pattern);
      final Expression<bool> tagMatch = _hasTagMatching(pattern);
      final Expression<bool> otherMatch =
          _like(items.url, pattern) |
          _like(items.source, pattern) |
          _like(items.description, pattern) |
          _like(collections.name, pattern) |
          tagMatch;
      query.where(titleMatch | otherMatch);
      anyTitleMatch = anyTitleMatch == null
          ? titleMatch
          : anyTitleMatch | titleMatch;
      anyTagMatch = anyTagMatch == null ? tagMatch : anyTagMatch | tagMatch;
    }

    final Expression<int> relevance = CaseWhenExpression<int>(
      cases: <CaseWhen<bool, int>>[
        CaseWhen(anyTitleMatch!, then: const Constant<int>(0)),
        CaseWhen(anyTagMatch!, then: const Constant<int>(1)),
      ],
      orElse: const Constant<int>(2),
    );
    query.orderBy(
      sort == null
          ? <OrderingTerm>[
              OrderingTerm(expression: relevance),
              OrderingTerm.desc(items.createdAt),
              OrderingTerm.asc(items.id),
            ]
          : _itemOrdering(sort),
    );
    query.limit(limit);
    return query.watch().map((List<TypedResult> rows) {
      return rows.map(_mapRow).toList(growable: false);
    });
  }

  /// One item joined with its collection row, or `null` when missing.
  Stream<ItemWithCollectionRow?> watchItemRow(String id) {
    final JoinedSelectStatement<HasResultSet, dynamic> query = _baseItemQuery()
      ..where(items.id.equals(id))
      ..orderBy(<OrderingTerm>[
        OrderingTerm.desc(items.createdAt),
        OrderingTerm.asc(items.id),
      ]);
    return query.watchSingleOrNull().map((TypedResult? row) {
      return row == null ? null : _mapRow(row);
    });
  }

  /// SQL GROUP BY count per stored type value.
  Stream<Map<String, int>> watchCountByType() {
    return customSelect(
      'SELECT type, COUNT(*) AS item_count FROM items GROUP BY type',
      readsFrom: <ResultSetImplementation<dynamic, dynamic>>{items},
    ).watch().map((List<QueryRow> rows) {
      return <String, int>{
        for (final QueryRow row in rows)
          row.read<String>('type'): row.read<int>('item_count'),
      };
    });
  }

  /// Total number of items (used by the debug seeder).
  Future<int> countAll() async {
    final countExp = items.id.count();
    final query = selectOnly(items)..addColumns(<Expression<Object>>[countExp]);
    final TypedResult row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  // --- Writes ---

  Future<ItemRow?> findById(String id) {
    return (select(
      items,
    )..where(($ItemsTable t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<ItemRow?> findByNormalizedUrl(String normalizedUrl) {
    return (select(items)
          ..where(($ItemsTable t) => t.normalizedUrl.equals(normalizedUrl))
          ..orderBy(<OrderClauseGenerator<$ItemsTable>>[
            ($ItemsTable t) => OrderingTerm.desc(t.createdAt),
            ($ItemsTable t) => OrderingTerm.asc(t.id),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> insertItem(ItemsCompanion row) => into(items).insert(row);

  Future<int> updateItem(String id, ItemsCompanion changes) {
    return (update(
      items,
    )..where(($ItemsTable t) => t.id.equals(id))).write(changes);
  }

  Future<int> deleteItem(String id) {
    return (delete(items)..where(($ItemsTable t) => t.id.equals(id))).go();
  }
}
