import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/repository_providers.dart';
import '../../../app/providers/settings_providers.dart';
import '../../../data/models/item_filter.dart';
import '../../../data/models/item_type.dart';
import '../../../data/models/saved_item.dart';
import '../../../data/models/sort_order.dart';
import '../../../data/models/tag.dart';

/// Request key for [filteredItemsProvider]: SQL filter, SQL sort, optional
/// row cap and optional collection id. Value equality reuses one stream per
/// distinct key.
class ItemListQuery {
  const ItemListQuery({
    this.filter = const ItemFilter(),
    this.sort = ItemSort.newest,
    this.limit,
    this.collectionId,
  });

  final ItemFilter filter;
  final ItemSort sort;
  final int? limit;
  final String? collectionId;

  @override
  bool operator ==(Object other) {
    return other is ItemListQuery &&
        filter == other.filter &&
        sort == other.sort &&
        limit == other.limit &&
        collectionId == other.collectionId;
  }

  @override
  int get hashCode => Object.hash(filter, sort, limit, collectionId);
}

/// Filtered and sorted saved items, all done in SQL.
final filteredItemsProvider = StreamProvider.autoDispose
    .family<List<SavedItem>, ItemListQuery>((Ref ref, ItemListQuery query) {
      final ItemFilter filter = query.filter.copyWith(
        types: query.filter.types,
        clearCollection: query.collectionId == null,
      );
      if (query.collectionId != null) {
        return ref
            .watch(itemRepositoryProvider)
            .watchByCollection(
              query.collectionId!,
              sort: query.sort,
              filter: filter,
            );
      }
      return ref
          .watch(itemRepositoryProvider)
          .watchAll(sort: query.sort, filter: filter, limit: query.limit);
    });

/// S02 session state: active type chip (index into `kFilterOptions`) and sort.
class SavedListState {
  const SavedListState({this.filterIndex = 0, this.sort = ItemSort.newest});

  final int filterIndex;
  final ItemSort sort;

  SavedListState copyWith({int? filterIndex, ItemSort? sort}) {
    return SavedListState(
      filterIndex: filterIndex ?? this.filterIndex,
      sort: sort ?? this.sort,
    );
  }
}

/// S02 chip (session-only) and sort state. The sort order is persisted in
/// settings (C4); the chip resets with the screen session.
class SavedListController extends Notifier<SavedListState> {
  @override
  SavedListState build() {
    final ItemSort saved = ref.read(settingsControllerProvider).savedSort;
    return SavedListState(sort: saved);
  }

  void selectFilter(int index) {
    state = state.copyWith(filterIndex: index);
  }

  void selectSort(ItemSort sort) {
    state = state.copyWith(sort: sort);
    ref.read(settingsControllerProvider.notifier).setSavedSort(sort);
  }
}

final NotifierProvider<SavedListController, SavedListState> savedListProvider =
    NotifierProvider.autoDispose<SavedListController, SavedListState>(
      SavedListController.new,
    );

/// S02 Saved: all items, newest first.
final StreamProvider<List<SavedItem>> allItemsProvider =
    StreamProvider<List<SavedItem>>((Ref ref) {
      return ref.watch(itemRepositoryProvider).watchAll();
    });

/// S05 Content Details: one item with its tags and collection name.
final itemByIdProvider = StreamProvider.family<SavedItem?, String>((
  Ref ref,
  String id,
) {
  return ref.watch(itemRepositoryProvider).watchById(id);
});

/// Item counts per content type, from SQL GROUP BY.
final StreamProvider<Map<ItemType, int>> itemCountsByTypeProvider =
    StreamProvider<Map<ItemType, int>>((Ref ref) {
      return ref.watch(itemRepositoryProvider).watchCountByType();
    });

/// All tags in creation order.
final StreamProvider<List<Tag>> allTagsProvider = StreamProvider<List<Tag>>((
  Ref ref,
) {
  return ref.watch(tagRepositoryProvider).watchAll();
});

/// Top tags by usage count (SQL), used by S07 suggestions.
final StreamProvider<List<Tag>> topTagsProvider = StreamProvider<List<Tag>>((
  Ref ref,
) {
  return ref.watch(tagRepositoryProvider).watchTopTags(limit: 5);
});
