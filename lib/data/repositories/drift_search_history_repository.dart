import '../clock.dart';
import '../database/daos/search_history_dao.dart';
import 'search_history_repository.dart';

/// Drift-backed [SearchHistoryRepository]. Keeps the newest 10 queries.
class DriftSearchHistoryRepository implements SearchHistoryRepository {
  DriftSearchHistoryRepository({
    required SearchHistoryDao historyDao,
    required this.clock,
  }) : _history = historyDao;

  static const int maxEntries = 10;

  final SearchHistoryDao _history;
  final Clock clock;

  String _normalize(String query) =>
      query.trim().replaceAll(RegExp(r'\s+'), ' ');

  @override
  Stream<List<String>> watchRecent({int limit = maxEntries}) {
    return _history.watchRecentRows(limit: limit).map((historyRows) {
      return historyRows.map((row) => row.query).toList(growable: false);
    });
  }

  @override
  Future<void> record(String query) async {
    final String normalized = _normalize(query);
    if (normalized.isEmpty) return;
    await _history.upsertRecent(
      query: normalized,
      lastUsedAt: clock().toUtc().millisecondsSinceEpoch,
    );
    await _history.trimTo(maxEntries);
  }

  @override
  Future<void> remove(String query) async {
    final String normalized = _normalize(query);
    if (normalized.isEmpty) return;
    await _history.deleteByQuery(normalized);
  }

  @override
  Future<void> clear() async {
    await _history.deleteAll();
  }
}
