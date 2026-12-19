import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/item_tags.dart';
import '../tables/tags.dart';

part 'tag_dao.g.dart';

/// Drift data access for tags and item-tag links.
@DriftAccessor(tables: <Type>[Tags, ItemTags])
class TagDao extends DatabaseAccessor<AppDatabase> with _$TagDaoMixin {
  TagDao(super.db);

  /// All tags in creation order.
  Stream<List<TagRow>> watchAllRows() {
    return (select(tags)..orderBy(<OrderClauseGenerator<$TagsTable>>[
          ($TagsTable t) => OrderingTerm.asc(t.createdAt),
          ($TagsTable t) => OrderingTerm.asc(t.id),
        ]))
        .watch();
  }

  /// Every item-tag link joined with its tag row, optionally for one item.
  /// One batched query for all items (no N+1).
  Stream<List<TypedResult>> watchItemTagRows({String? itemId}) {
    final JoinedSelectStatement<HasResultSet, dynamic> query = select(itemTags)
        .join(<Join<HasResultSet, dynamic>>[
          innerJoin(tags, tags.id.equalsExp(itemTags.tagId)),
        ]);
    if (itemId != null) {
      query.where(itemTags.itemId.equals(itemId));
    }
    query.orderBy(<OrderingTerm>[
      OrderingTerm.asc(tags.createdAt),
      OrderingTerm.asc(tags.id),
    ]);
    return query.watch();
  }

  /// Tags attached to one item.
  Stream<List<TagRow>> watchForItemRows(String itemId) {
    return watchItemTagRows(itemId: itemId).map((List<TypedResult> rows) {
      return rows
          .map((TypedResult row) => row.readTable(tags))
          .toList(growable: false);
    });
  }

  /// Total number of tags (used by the debug seeder).
  Future<int> countAll() async {
    final countExp = tags.id.count();
    final query = selectOnly(tags)..addColumns(<Expression<Object>>[countExp]);
    final TypedResult row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }
}
