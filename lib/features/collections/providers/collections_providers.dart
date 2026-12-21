import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/repository_providers.dart';
import '../../../app/providers/settings_providers.dart';
import '../../../data/models/collection.dart';
import '../../../data/models/collection_summary.dart';
import '../../../data/models/library_totals.dart';
import '../../../data/models/saved_item.dart';
import '../../../data/models/sort_order.dart';

/// S03 Collections: all collections with derived counts and cover previews.
final StreamProvider<List<CollectionSummary>> collectionsProvider =
    StreamProvider<List<CollectionSummary>>((Ref ref) {
      return ref.watch(collectionRepositoryProvider).watchAll();
    });

/// S03 Collections sorted in SQL by one of the collection sort orders.
final collectionsBySortProvider = StreamProvider.autoDispose
    .family<List<CollectionSummary>, CollectionSort>((
      Ref ref,
      CollectionSort sort,
    ) {
      return ref.watch(collectionRepositoryProvider).watchAll(sort: sort);
    });

/// S03 sort state. The sort order is persisted in settings (C4).
class CollectionsSortController extends Notifier<CollectionSort> {
  @override
  CollectionSort build() {
    return ref.read(settingsControllerProvider).collectionsSort;
  }

  void select(CollectionSort sort) {
    state = sort;
    ref.read(settingsControllerProvider.notifier).setCollectionsSort(sort);
  }
}

final NotifierProvider<CollectionsSortController, CollectionSort>
collectionsSortProvider =
    NotifierProvider.autoDispose<CollectionsSortController, CollectionSort>(
      CollectionsSortController.new,
    );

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

/// S04 session state: active type chip and sort.
class CollectionListState {
  const CollectionListState({
    this.filterIndex = 0,
    this.sort = ItemSort.newest,
  });

  final int filterIndex;
  final ItemSort sort;

  CollectionListState copyWith({int? filterIndex, ItemSort? sort}) {
    return CollectionListState(
      filterIndex: filterIndex ?? this.filterIndex,
      sort: sort ?? this.sort,
    );
  }
}

/// In-memory S04 chip and sort state. Auto-disposes with the screen session.
class CollectionListController extends Notifier<CollectionListState> {
  @override
  CollectionListState build() => const CollectionListState();

  void selectFilter(int index) {
    state = state.copyWith(filterIndex: index);
  }

  void selectSort(ItemSort sort) {
    state = state.copyWith(sort: sort);
  }
}

final NotifierProvider<CollectionListController, CollectionListState>
collectionListProvider =
    NotifierProvider.autoDispose<CollectionListController, CollectionListState>(
      CollectionListController.new,
    );
