import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/search_history.dart';

part 'search_history_dao.g.dart';

/// Drift data access for recent searches.
@DriftAccessor(tables: <Type>[SearchHistory])
class SearchHistoryDao extends DatabaseAccessor<AppDatabase>
    with _$SearchHistoryDaoMixin {
  SearchHistoryDao(super.db);

  /// Recent queries, newest first, at most [limit] rows.
  Stream<List<SearchHistoryRow>> watchRecentRows({int limit = 10}) {
    return (select(searchHistory)
          ..orderBy(<OrderClauseGenerator<$SearchHistoryTable>>[
            ($SearchHistoryTable t) => OrderingTerm.desc(t.lastUsedAt),
            ($SearchHistoryTable t) => OrderingTerm.asc(t.query),
          ])
          ..limit(limit))
        .watch();
  }

  /// Inserts [query] as the newest entry, replacing a case-insensitive match.
  Future<void> upsertRecent({
    required String query,
    required int lastUsedAt,
  }) async {
    await transaction<void>(() async {
      // The column uses COLLATE NOCASE, so `=` matches case-insensitively.
      await (delete(
        searchHistory,
      )..where(($SearchHistoryTable t) => t.query.equals(query))).go();
      await into(searchHistory).insert(
        SearchHistoryCompanion.insert(query: query, lastUsedAt: lastUsedAt),
      );
    });
  }

  /// Deletes rows beyond the newest [keep] entries.
  Future<void> trimTo(int keep) async {
    await transaction<void>(() async {
      final List<SearchHistoryRow> rows =
          await (select(searchHistory)
                ..orderBy(<OrderClauseGenerator<$SearchHistoryTable>>[
                  ($SearchHistoryTable t) => OrderingTerm.desc(t.lastUsedAt),
                  ($SearchHistoryTable t) => OrderingTerm.asc(t.query),
                ]))
              .get();
      if (rows.length <= keep) return;
      for (final SearchHistoryRow row in rows.skip(keep)) {
        await (delete(
          searchHistory,
        )..where(($SearchHistoryTable t) => t.query.equals(row.query))).go();
      }
    });
  }

  /// Deletes one query (case-insensitive). Returns rows removed.
  Future<int> deleteByQuery(String query) {
    return (delete(
      searchHistory,
    )..where(($SearchHistoryTable t) => t.query.equals(query))).go();
  }

  /// Deletes every recent query.
  Future<int> deleteAll() => delete(searchHistory).go();
}
