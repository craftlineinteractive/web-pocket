import '../models/collection.dart';
import '../models/collection_summary.dart';
import '../models/library_totals.dart';
import '../models/sort_order.dart';

/// Read and write access to collections. Pure Dart (no Flutter imports).
abstract interface class CollectionRepository {
  /// All collections with derived item counts and cover preview types, in
  /// the requested SQL order (default: newest update first).
  Stream<List<CollectionSummary>> watchAll({
    CollectionSort sort = CollectionSort.newest,
  });

  /// One collection, or `null` when missing.
  Stream<Collection?> watchById(String id);

  /// Library-wide total items and total collections, from SQL COUNT.
  Stream<LibraryTotals> watchTotals();

  /// Validates and inserts a collection. Name is trimmed, 1-40 chars and
  /// unique case-insensitively (duplicate -> DuplicateException).
  Future<Collection> create(String name, String iconKey, {String? description});

  /// Validates and updates a collection; bumps `updatedAt`.
  Future<Collection> update(
    String id, {
    required String name,
    required String iconKey,
    String? description,
  });

  /// Deletes a collection. Its items stay in the library and become unfiled
  /// (foreign key ON DELETE SET NULL). Tags and tag links are untouched.
  Future<void> delete(String id);
}
