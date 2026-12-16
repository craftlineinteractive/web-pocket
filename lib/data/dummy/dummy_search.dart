import '../models/item_type.dart';

/// Static search data for the UI-only phase (MOCKUP.md section 6, S07).
///
/// Results reference existing dummy items by id; the screen resolves them
/// through `LibrarySnapshot.itemById`, so titles, types and sources stay in
/// sync with `assets/dummy/items.json`. No query filtering happens anywhere.
class DummySearch {
  const DummySearch();

  /// Query text shown in the S07 mockup state.
  static const String initialQuery = 'design';

  /// Recent search strings, newest first.
  ///
  /// The mockup designs no empty-query state, so S07 does not render these
  /// yet; they are here for the search-history state in a later phase.
  static const List<String> recentSearches = <String>[
    'design',
    'reading habits',
    'offline storage',
    'material 3',
  ];

  /// Suggested tag ids, taken from `assets/dummy/tags.json`.
  static const List<String> suggestedTagIds = <String>[
    'tag-design',
    'tag-tokens',
    'tag-reading',
    'tag-productivity',
  ];

  /// Suggested content types (all types that exist in the dummy library).
  static const List<ItemType> suggestedTypes = <ItemType>[
    ItemType.website,
    ItemType.social,
    ItemType.video,
    ItemType.image,
    ItemType.article,
    ItemType.note,
    ItemType.custom,
  ];

  /// Result item ids in the mockup's result order.
  static const List<String> resultItemIds = <String>[
    'item-01',
    'item-12',
    'item-13',
    'item-14',
    'item-15',
    'item-16',
  ];
}
