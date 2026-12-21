/// Read and write access to recent search queries. Pure Dart, no Flutter.
abstract interface class SearchHistoryRepository {
  /// Most recent queries first, at most [limit] entries.
  Stream<List<String>> watchRecent({int limit = 10});

  /// Saves [query] as the newest entry. Blank queries are ignored and
  /// duplicates are matched case-insensitively. Keeps only the newest 10.
  Future<void> record(String query);

  /// Removes one query (case-insensitive).
  Future<void> remove(String query);

  /// Removes all recent queries.
  Future<void> clear();
}
