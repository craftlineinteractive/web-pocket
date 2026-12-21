import 'package:drift/drift.dart';

/// Recent search queries (newest first, at most 10 kept).
///
/// [query] is unique case-insensitively (`COLLATE NOCASE`) so "Design" and
/// "design" count as one entry. [lastUsedAt] is UTC epoch milliseconds. The
/// index on [lastUsedAt] serves the newest-first list and the trim query.
@TableIndex(
  name: 'idx_search_history_last_used_at',
  columns: <Symbol>{#lastUsedAt},
)
@DataClassName('SearchHistoryRow')
class SearchHistory extends Table {
  TextColumn get query =>
      text().customConstraint('NOT NULL UNIQUE COLLATE NOCASE')();
  IntColumn get lastUsedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{query};
}
