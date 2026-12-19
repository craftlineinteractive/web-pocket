import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/collections.dart';
import '../tables/items.dart';

part 'item_dao.g.dart';

/// An item row joined with its collection row (nullable).
class ItemWithCollectionRow {
  const ItemWithCollectionRow({required this.item, this.collection});

  final ItemRow item;
  final CollectionRow? collection;
}

/// Drift data access for saved items.
@DriftAccessor(tables: <Type>[Items, Collections])
class ItemDao extends DatabaseAccessor<AppDatabase> with _$ItemDaoMixin {
  ItemDao(super.db);

  JoinedSelectStatement<HasResultSet, dynamic> _itemQuery({
    String? collectionId,
    String? itemId,
    int? limit,
  }) {
    final JoinedSelectStatement<HasResultSet, dynamic> query = select(items)
        .join(<Join<HasResultSet, dynamic>>[
          leftOuterJoin(
            collections,
            collections.id.equalsExp(items.collectionId),
          ),
        ]);
    if (collectionId != null) {
      query.where(items.collectionId.equals(collectionId));
    }
    if (itemId != null) {
      query.where(items.id.equals(itemId));
    }
    query.orderBy(<OrderingTerm>[
      OrderingTerm.desc(items.createdAt),
      OrderingTerm.asc(items.id),
    ]);
    if (limit != null) {
      query.limit(limit);
    }
    return query;
  }

  ItemWithCollectionRow _mapRow(TypedResult row) {
    return ItemWithCollectionRow(
      item: row.readTable(items),
      collection: row.readTableOrNull(collections),
    );
  }

  /// Items joined with their collection row (for the collection name),
  /// newest first. Emits again whenever items or collections change.
  Stream<List<ItemWithCollectionRow>> watchItemRows({
    String? collectionId,
    int? limit,
  }) {
    return _itemQuery(collectionId: collectionId, limit: limit).watch().map((
      List<TypedResult> rows,
    ) {
      return rows.map(_mapRow).toList(growable: false);
    });
  }

  /// One item joined with its collection row, or `null` when missing.
  Stream<ItemWithCollectionRow?> watchItemRow(String id) {
    return _itemQuery(itemId: id).watchSingleOrNull().map((TypedResult? row) {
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
