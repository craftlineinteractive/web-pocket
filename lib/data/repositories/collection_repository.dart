import '../models/collection.dart';
import '../models/collection_summary.dart';
import '../models/library_totals.dart';

/// Read access to collections. Pure Dart (no Flutter imports).
abstract interface class CollectionRepository {
  /// All collections with derived item counts and cover preview types,
  /// most recently updated first.
  Stream<List<CollectionSummary>> watchAll();

  /// One collection, or `null` when missing.
  Stream<Collection?> watchById(String id);

  /// Library-wide total items and total collections, from SQL COUNT.
  Stream<LibraryTotals> watchTotals();
}
