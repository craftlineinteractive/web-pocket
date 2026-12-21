import 'item_type.dart';

/// Date saved window for [ItemFilter]. Mirrors the S07 filter accordion.
enum DateSavedFilter { anyTime, today, last7Days, last30Days }

/// Structured filter for saved item lists (S01, S02, S04, S07).
///
/// Empty [types] means all types. Empty [tagIds] means all tags; when set, an
/// item matches if it has any of the listed tag ids. [collectionId] and
/// [unfiledOnly] are mutually exclusive at the UI edge.
class ItemFilter {
  const ItemFilter({
    this.types = const <ItemType>{},
    this.favoritesOnly = false,
    this.tagIds = const <String>{},
    this.collectionId,
    this.unfiledOnly = false,
    this.dateSaved = DateSavedFilter.anyTime,
  });

  final Set<ItemType> types;
  final bool favoritesOnly;
  final Set<String> tagIds;
  final String? collectionId;
  final bool unfiledOnly;
  final DateSavedFilter dateSaved;

  bool get isEmpty =>
      types.isEmpty &&
      !favoritesOnly &&
      tagIds.isEmpty &&
      collectionId == null &&
      !unfiledOnly &&
      dateSaved == DateSavedFilter.anyTime;

  bool get hasActiveFilters => !isEmpty;

  ItemFilter copyWith({
    Set<ItemType>? types,
    bool? favoritesOnly,
    Set<String>? tagIds,
    String? collectionId,
    bool clearCollection = false,
    bool? unfiledOnly,
    DateSavedFilter? dateSaved,
  }) {
    return ItemFilter(
      types: types ?? this.types,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      tagIds: tagIds ?? this.tagIds,
      collectionId: clearCollection
          ? null
          : (collectionId ?? this.collectionId),
      unfiledOnly: unfiledOnly ?? this.unfiledOnly,
      dateSaved: dateSaved ?? this.dateSaved,
    );
  }

  static bool _setEquals<T>(Set<T> a, Set<T> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (final T value in a) {
      if (!b.contains(value)) return false;
    }
    return true;
  }

  @override
  bool operator ==(Object other) {
    return other is ItemFilter &&
        _setEquals(types, other.types) &&
        favoritesOnly == other.favoritesOnly &&
        _setEquals(tagIds, other.tagIds) &&
        collectionId == other.collectionId &&
        unfiledOnly == other.unfiledOnly &&
        dateSaved == other.dateSaved;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(types),
    favoritesOnly,
    Object.hashAllUnordered(tagIds),
    collectionId,
    unfiledOnly,
    dateSaved,
  );
}
