import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/collections.dart';
import '../tables/items.dart';

part 'item_dao.g.dart';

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

  /// Items joined with their collection row (for the collection name),
  /// newest first. Emits again whenever items or collections change.
  Stream<List<TypedResult>> watchItemRows({String? collectionId, int? limit}) {
    return _itemQuery(collectionId: collectionId, limit: limit).watch();
  }

  /// One item joined with its collection row, or `null` when missing.
  Stream<TypedResult?> watchItemRow(String id) {
    return _itemQuery(itemId: id).watchSingleOrNull();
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
}
