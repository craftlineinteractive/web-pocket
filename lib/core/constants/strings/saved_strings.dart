/// Strings for this part of the app. See `app_strings.dart` for the barrel.
abstract final class SavedStrings {
  // S02 Saved
  static const String savedTitle = 'Saved';
  static const String savedSubtitle = "Everything you've collected.";
  static const String savedSearchHint = 'Search your saved content...';
  static const String savedAllSaved = 'All Saved';
  static const String savedSortLabel = 'Recently Saved';
  static const String savedSortOldest = 'Oldest Saved';
  static const String savedSortTitleAZ = 'Title A-Z';
  static const String savedSortTitleZA = 'Title Z-A';

  /// Tooltip of the icon-only sort control on narrow toolbars.
  static const String sortTooltip = 'Sort';
  static const String savedItemSingular = 'item';
  static const String savedItemsSuffix = 'items';

  // INVENTED (C1)
  static const String savedEmptyTitle = 'Nothing saved yet';
  static const String savedEmptyBody =
      'Content you save will appear here, ready to organize.';

  // INVENTED (C3): active type chip with no matching items.
  static const String savedFilterEmptyTitle = 'No matching items';
  static const String savedFilterEmptyBody =
      'Try another filter to see your saved content.';
}
