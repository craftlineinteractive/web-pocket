import 'item_filter.dart';
import 'sort_order.dart';

/// A search request: text terms plus optional filters, sort and collection
/// scope.
///
/// The text is trimmed, then split on whitespace. Every term must match (AND).
/// An empty term list with no active filter returns nothing; an empty term
/// list with filters set returns the filtered items.
class SearchQuery {
  SearchQuery(
    String text, {
    this.filters = const ItemFilter(),
    this.sort,
    this.scopeCollectionId,
  }) : text = text.trim(),
       terms = _split(text);

  final String text;
  final List<String> terms;
  final ItemFilter filters;

  /// Optional explicit sort. `null` keeps relevance order for text searches.
  final ItemSort? sort;

  /// Collection scope (S04 searches). Overrides `filters.collectionId`.
  final String? scopeCollectionId;

  bool get isEmpty => terms.isEmpty;

  /// Filters plus the collection scope.
  ItemFilter get effectiveFilter {
    if (scopeCollectionId == null) return filters;
    return filters.copyWith(collectionId: scopeCollectionId);
  }

  bool get hasFilterOrScope => effectiveFilter.hasActiveFilters;

  static List<String> _split(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) return const <String>[];
    return trimmed
        .split(RegExp(r'\s+'))
        .where((String term) => term.isNotEmpty)
        .toList(growable: false);
  }
}
