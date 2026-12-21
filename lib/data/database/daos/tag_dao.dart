import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/item_tags.dart';
import '../tables/tags.dart';

part 'tag_dao.g.dart';

/// One item-tag link joined with its tag row.
class ItemTagLinkRow {
  const ItemTagLinkRow({required this.itemId, required this.tag});

  final String itemId;
  final TagRow tag;
}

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
  Stream<List<ItemTagLinkRow>> watchItemTagRows({String? itemId}) {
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
    return query.watch().map((List<TypedResult> rows) {
      return rows
          .map((TypedResult row) {
            return ItemTagLinkRow(
              itemId: row.readTable(itemTags).itemId,
              tag: row.readTable(tags),
            );
          })
          .toList(growable: false);
    });
  }

  /// Top tags by usage count (SQL), most used first. Ties order by name
  /// (case-insensitive), then id. At most [limit] rows.
  Stream<List<TagRow>> watchTopTagRows({int limit = 5}) {
    final JoinedSelectStatement<HasResultSet, dynamic> query = select(tags)
        .join(<Join<HasResultSet, dynamic>>[
          innerJoin(itemTags, itemTags.tagId.equalsExp(tags.id)),
        ]);
    query.groupBy(<Expression<Object>>[tags.id]);
    query.orderBy(<OrderingTerm>[
      OrderingTerm(expression: itemTags.tagId.count(), mode: OrderingMode.desc),
      OrderingTerm(
        expression: const CustomExpression<String>('tags.name COLLATE NOCASE'),
      ),
      OrderingTerm.asc(tags.id),
    ]);
    query.limit(limit);
    return query.watch().map((List<TypedResult> rows) {
      return rows
          .map((TypedResult row) => row.readTable(tags))
          .toList(growable: false);
    });
  }

  /// Tags attached to one item.
  Stream<List<TagRow>> watchForItemRows(String itemId) {
    return watchItemTagRows(itemId: itemId).map((List<ItemTagLinkRow> rows) {
      return rows.map((ItemTagLinkRow row) => row.tag).toList(growable: false);
    });
  }

  /// Total number of tags (used by the debug seeder).
  Future<int> countAll() async {
    final countExp = tags.id.count();
    final query = selectOnly(tags)..addColumns(<Expression<Object>>[countExp]);
    final TypedResult row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  // --- Writes ---

  /// All tag rows in creation order (used inside transactions).
  Future<List<TagRow>> allRows() {
    return (select(tags)..orderBy(<OrderClauseGenerator<$TagsTable>>[
          ($TagsTable t) => OrderingTerm.asc(t.createdAt),
          ($TagsTable t) => OrderingTerm.asc(t.id),
        ]))
        .get();
  }

  Future<TagRow?> findByName(String name) {
    return (select(
      tags,
    )..where(($TagsTable t) => t.name.equals(name))).getSingleOrNull();
  }

  Future<TagRow?> findById(String id) {
    return (select(
      tags,
    )..where(($TagsTable t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> insertTag(TagsCompanion row) => into(tags).insert(row);

  Future<int> deleteLinksForItem(String itemId) {
    return (delete(
      itemTags,
    )..where(($ItemTagsTable t) => t.itemId.equals(itemId))).go();
  }

  Future<void> insertLinks(List<ItemTagsCompanion> rows) async {
    if (rows.isEmpty) return;
    await batch((Batch batch) => batch.insertAll(itemTags, rows));
  }

  /// Tags for one item as a future (used by repository write results).
  Future<List<TagRow>> tagsForItem(String itemId) async {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        select(itemTags).join(<Join<HasResultSet, dynamic>>[
          innerJoin(tags, tags.id.equalsExp(itemTags.tagId)),
        ])..where(itemTags.itemId.equals(itemId));
    query.orderBy(<OrderingTerm>[
      OrderingTerm.asc(tags.createdAt),
      OrderingTerm.asc(tags.id),
    ]);
    final List<TypedResult> rows = await query.get();
    return rows.map((TypedResult row) => row.readTable(tags)).toList();
  }

  Future<List<String>> tagIdsForItem(String itemId) async {
    final List<ItemTagRow> rows = await (select(
      itemTags,
    )..where(($ItemTagsTable t) => t.itemId.equals(itemId))).get();
    return rows.map((ItemTagRow r) => r.tagId).toList(growable: false);
  }
}
