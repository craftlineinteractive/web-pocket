import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/repository_providers.dart';
import '../../../data/models/item_filter.dart';
import '../../../data/models/item_type.dart';
import '../../../data/models/saved_item.dart';
import '../../../data/models/search_query.dart';

/// In-memory state of one S07 search session (never persisted).
///
/// [input] is the field text. [activeQuery] is the debounced query that drives
/// the SQL search. [filter] is applied; [draftFilter] is edited inside the
/// filter accordion until Apply.
class SearchState {
  const SearchState({
    this.input = '',
    this.activeQuery = '',
    this.filter = const ItemFilter(),
    this.draftFilter = const ItemFilter(),
    this.filtersExpanded = false,
    this.scopeCollectionId,
  });

  final String input;
  final String activeQuery;
  final ItemFilter filter;
  final ItemFilter draftFilter;
  final bool filtersExpanded;
  final String? scopeCollectionId;

  bool get hasActiveQuery => activeQuery.trim().isNotEmpty;

  bool get hasScopeCollection => scopeCollectionId != null;

  SearchState copyWith({
    String? input,
    String? activeQuery,
    ItemFilter? filter,
    ItemFilter? draftFilter,
    bool? filtersExpanded,
    String? scopeCollectionId,
    bool clearScope = false,
  }) {
    return SearchState(
      input: input ?? this.input,
      activeQuery: activeQuery ?? this.activeQuery,
      filter: filter ?? this.filter,
      draftFilter: draftFilter ?? this.draftFilter,
      filtersExpanded: filtersExpanded ?? this.filtersExpanded,
      scopeCollectionId: clearScope
          ? null
          : (scopeCollectionId ?? this.scopeCollectionId),
    );
  }
}

/// S07 controller: owns the 250 ms typing debounce, applied/draft filters,
/// accordion state, scope collection and search history writes.
class SearchStateController extends Notifier<SearchState> {
  static const Duration debounce = Duration(milliseconds: 250);

  Timer? _timer;

  @override
  SearchState build() {
    ref.onDispose(() => _timer?.cancel());
    return const SearchState();
  }

  /// Resets state for a newly opened S07 route.
  void initialise({String? scopeCollectionId, bool openFilters = false}) {
    _timer?.cancel();
    final ItemFilter initial = scopeCollectionId == null
        ? const ItemFilter()
        : ItemFilter(collectionId: scopeCollectionId);
    state = SearchState(
      filter: initial,
      draftFilter: initial,
      filtersExpanded: openFilters,
      scopeCollectionId: scopeCollectionId,
    );
  }

  /// Called on every field change. Searches 250 ms after the last change.
  void onQueryChanged(String text) {
    _timer?.cancel();
    if (text.trim().isEmpty) {
      state = state.copyWith(input: text, activeQuery: '');
      return;
    }
    state = state.copyWith(input: text);
    _timer = Timer(debounce, () {
      state = state.copyWith(activeQuery: state.input);
    });
  }

  /// Keyboard submit: searches at once and records history.
  void submit() {
    _timer?.cancel();
    final String raw = state.input.trim();
    state = state.copyWith(activeQuery: raw);
    unawaited(record(raw));
  }

  /// Opens a recent query: fills the field, searches at once, records it.
  void openRecent(String query) {
    _fillAndSearch(query);
    unawaited(record(query));
  }

  /// Runs a suggestion without changing search history.
  void openSuggestion(String query) {
    _fillAndSearch(query);
  }

  void _fillAndSearch(String query) {
    _timer?.cancel();
    state = state.copyWith(input: query, activeQuery: query);
  }

  /// The search field clear button.
  void clearInput() {
    _timer?.cancel();
    state = state.copyWith(input: '', activeQuery: '');
  }

  /// Called when a result row opens; saves the active query to history.
  void openResult() {
    unawaited(record(state.activeQuery));
  }

  Future<void> record(String query) {
    if (query.trim().isEmpty) return Future<void>.value();
    return ref.read(searchHistoryRepositoryProvider).record(query);
  }

  Future<void> removeRecent(String query) {
    return ref.read(searchHistoryRepositoryProvider).remove(query);
  }

  Future<void> clearRecent() {
    return ref.read(searchHistoryRepositoryProvider).clear();
  }

  void toggleFilters() {
    state = state.copyWith(filtersExpanded: !state.filtersExpanded);
  }

  /// Quick type chip on S07. Applies at once (also clears one collection
  /// filter only when the chip row is used; collection stays untouched).
  void setTypeFilter(ItemType? type) {
    final Set<ItemType> types = type == null
        ? const <ItemType>{}
        : <ItemType>{type};
    state = state.copyWith(
      filter: state.filter.copyWith(types: types),
      draftFilter: state.draftFilter.copyWith(types: types),
    );
  }

  /// Accordion draft edits (take effect on Apply).
  void setDraftType(ItemType? type) {
    state = state.copyWith(
      draftFilter: state.draftFilter.copyWith(
        types: type == null ? const <ItemType>{} : <ItemType>{type},
      ),
    );
  }

  void setDraftDate(DateSavedFilter date) {
    state = state.copyWith(
      draftFilter: state.draftFilter.copyWith(dateSaved: date),
    );
  }

  void setDraftCollection(String? collectionId) {
    state = state.copyWith(
      draftFilter: state.draftFilter.copyWith(
        collectionId: collectionId,
        clearCollection: collectionId == null,
      ),
    );
  }

  void applyFilters() {
    state = state.copyWith(filter: state.draftFilter);
  }

  /// Accordion Clear: resets applied and draft filters plus the scope chip.
  void clearFilters() {
    state = state.copyWith(
      filter: const ItemFilter(),
      draftFilter: const ItemFilter(),
      clearScope: true,
    );
  }

  /// Removes the S04 collection scope chip.
  void removeScopeCollection() {
    state = state.copyWith(
      filter: state.filter.copyWith(clearCollection: true),
      draftFilter: state.draftFilter.copyWith(clearCollection: true),
      clearScope: true,
    );
  }
}

/// S07 controller provider. Auto-disposes when the search route pops, so
/// sort/filter/query state lives only for one screen session.
final NotifierProvider<SearchStateController, SearchState>
searchControllerProvider =
    NotifierProvider.autoDispose<SearchStateController, SearchState>(
      SearchStateController.new,
    );

/// S07 results: SQL search over the debounced query with applied filters.
final StreamProvider<List<SavedItem>> searchResultsProvider =
    StreamProvider.autoDispose<List<SavedItem>>((Ref ref) {
      final String raw = ref.watch(
        searchControllerProvider.select((SearchState s) => s.activeQuery),
      );
      final ItemFilter filter = ref.watch(
        searchControllerProvider.select((SearchState s) => s.filter),
      );
      final SearchQuery query = SearchQuery(raw, filters: filter);
      if (query.isEmpty) {
        return Stream<List<SavedItem>>.value(const <SavedItem>[]);
      }
      return ref.watch(itemRepositoryProvider).search(query);
    });

/// S07 recent searches (newest first, at most 10).
final StreamProvider<List<String>> searchHistoryProvider =
    StreamProvider.autoDispose<List<String>>((Ref ref) {
      return ref.watch(searchHistoryRepositoryProvider).watchRecent();
    });
