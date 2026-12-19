import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/repository_providers.dart';
import '../../../data/models/collection.dart';
import '../../../data/models/collection_summary.dart';
import '../../../data/models/library_totals.dart';
import '../../../data/models/saved_item.dart';

/// S03 Collections: all collections with derived counts and cover previews.
final StreamProvider<List<CollectionSummary>> collectionsProvider =
    StreamProvider<List<CollectionSummary>>((Ref ref) {
      return ref.watch(collectionRepositoryProvider).watchAll();
    });

/// S03 stats strip: total saved items and total collections.
final StreamProvider<LibraryTotals> libraryTotalsProvider =
    StreamProvider<LibraryTotals>((Ref ref) {
      return ref.watch(collectionRepositoryProvider).watchTotals();
    });

/// S04 Collection Details: one collection, or null when missing.
final collectionByIdProvider = StreamProvider.family<Collection?, String>((
  Ref ref,
  String id,
) {
  return ref.watch(collectionRepositoryProvider).watchById(id);
});

/// S04 Collection Details: items filed in one collection.
final collectionItemsProvider = StreamProvider.family<List<SavedItem>, String>((
  Ref ref,
  String id,
) {
  return ref.watch(itemRepositoryProvider).watchByCollection(id);
});
