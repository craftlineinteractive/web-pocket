import 'package:drift/drift.dart';

import '../../models/sort_order.dart';
import '../app_database.dart';
import '../tables/collections.dart';
import '../tables/items.dart';

part 'collection_dao.g.dart';

/// One `(collectionId, type)` pair from the items table, ordered newest first.
class CollectionItemTypeRow {
  const CollectionItemTypeRow({required this.collectionId, required this.type});

  final String collectionId;
  final String type;
}

/// Drift data access for collections.
@DriftAccessor(tables: <Type>[Collections, Items])
class CollectionDao extends DatabaseAccessor<AppDatabase>
    with _$CollectionDaoMixin {
  CollectionDao(super.db);

  /// All collections in the requested SQL order (default: newest update).
  /// [CollectionSort.mostItems] orders by a SQL item COUNT.
  Stream<List<CollectionRow>> watchAllRows({
    CollectionSort sort = CollectionSort.newest,
  }) {
    const CustomExpression<String> nameNoCase = CustomExpression<String>(
      'collections.name COLLATE NOCASE',
    );
    if (sort == CollectionSort.mostItems) {
      final JoinedSelectStatement<HasResultSet, dynamic> query =
          select(collections).join(<Join<HasResultSet, dynamic>>[
            leftOuterJoin(items, items.collectionId.equalsExp(collections.id)),
          ]);
      query.groupBy(<Expression<Object>>[collections.id]);
      query.orderBy(<OrderingTerm>[
        OrderingTerm(expression: items.id.count(), mode: OrderingMode.desc),
        OrderingTerm(expression: nameNoCase),
        OrderingTerm.asc(collections.id),
      ]);
      return query.watch().map((List<TypedResult> rows) {
        return rows
            .map((TypedResult row) => row.readTable(collections))
            .toList(growable: false);
      });
    }
    final List<OrderClauseGenerator<$CollectionsTable>> order = switch (sort) {
      CollectionSort.newest => <OrderClauseGenerator<$CollectionsTable>>[
        ($CollectionsTable t) => OrderingTerm.desc(t.updatedAt),
        ($CollectionsTable t) => OrderingTerm.asc(t.id),
      ],
      CollectionSort.nameAZ => <OrderClauseGenerator<$CollectionsTable>>[
        ($CollectionsTable t) => OrderingTerm(expression: nameNoCase),
        ($CollectionsTable t) => OrderingTerm.asc(t.id),
      ],
      CollectionSort.mostItems => throw StateError('handled above'),
    };
    return (select(collections)..orderBy(order)).watch();
  }

  /// One collection row, or `null` when missing.
  Stream<CollectionRow?> watchByIdRow(String id) {
    return (select(
      collections,
    )..where(($CollectionsTable t) => t.id.equals(id))).watchSingleOrNull();
  }

  /// Every filed item's `(collectionId, type)`, newest first. Used to derive
  /// counts and cover preview tiles in one batched query (no N+1).
  Stream<List<CollectionItemTypeRow>> watchItemTypesByCollection() {
    return customSelect(
      'SELECT collection_id, type FROM items '
      'WHERE collection_id IS NOT NULL '
      'ORDER BY created_at DESC, id ASC',
      readsFrom: <ResultSetImplementation<dynamic, dynamic>>{items},
    ).watch().map((List<QueryRow> rows) {
      return rows
          .map(
            (QueryRow row) => CollectionItemTypeRow(
              collectionId: row.read<String>('collection_id'),
              type: row.read<String>('type'),
            ),
          )
          .toList(growable: false);
    });
  }

  /// Total items and total collections as one SQL row.
  Stream<({int totalItems, int totalCollections})> watchTotals() {
    return customSelect(
      'SELECT '
      '(SELECT COUNT(*) FROM items) AS total_items, '
      '(SELECT COUNT(*) FROM collections) AS total_collections',
      readsFrom: <ResultSetImplementation<dynamic, dynamic>>{
        items,
        collections,
      },
    ).watchSingle().map((QueryRow row) {
      return (
        totalItems: row.read<int>('total_items'),
        totalCollections: row.read<int>('total_collections'),
      );
    });
  }

  /// Total number of collections (used by the debug seeder).
  Future<int> countAll() async {
    final countExp = collections.id.count();
    final query = selectOnly(collections)
      ..addColumns(<Expression<Object>>[countExp]);
    final TypedResult row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  // --- Writes ---

  Future<CollectionRow?> findById(String id) {
    return (select(
      collections,
    )..where(($CollectionsTable t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Case-insensitive lookup because the column uses `COLLATE NOCASE`.
  Future<CollectionRow?> findByName(String name) {
    return (select(
      collections,
    )..where(($CollectionsTable t) => t.name.equals(name))).getSingleOrNull();
  }

  Future<void> insertCollection(CollectionsCompanion row) =>
      into(collections).insert(row);

  Future<int> updateCollection(String id, CollectionsCompanion changes) {
    return (update(
      collections,
    )..where(($CollectionsTable t) => t.id.equals(id))).write(changes);
  }

  Future<int> deleteCollection(String id) {
    return (delete(
      collections,
    )..where(($CollectionsTable t) => t.id.equals(id))).go();
  }

  /// Bumps `updatedAt` so "Recently Updated" ordering reflects item moves.
  Future<int> touch(String id, int updatedAt) {
    return (update(collections)
          ..where(($CollectionsTable t) => t.id.equals(id)))
        .write(CollectionsCompanion(updatedAt: Value<int>(updatedAt)));
  }
}
