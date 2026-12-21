/// Strings for this part of the app. See `app_strings.dart` for the barrel.
abstract final class SearchStrings {
  // S07 Search
  static const String searchHint = 'Search anything...';
  static const String searchFilterReferenceTitle =
      'Filter Interaction Reference';
  static const String searchFilterContentType = 'CONTENT TYPE';
  static const String searchFilterDateSaved = 'DATE SAVED';
  static const String searchFilterCollection = 'COLLECTION';
  static const String searchAllCollections = 'All Collections';
  static const String searchDateAnyTime = 'Any Time';
  static const String searchDateToday = 'Today';
  static const String searchDateLast7Days = 'Last 7 Days';
  static const String searchDateLast30Days = 'Last 30 Days';
  static const String searchClearAction = 'Clear';
  static const String searchApplyAction = 'Apply';

  // INVENTED (C3): states the mockup does not draw (recent searches, empty
  // query prompt, empty results, row menu tooltip, removable scope chip).
  static const String searchRecentTitle = 'Recent searches';
  static const String searchClearRecent = 'Clear all';
  static const String searchRemoveRecentTooltip = 'Remove search';
  static const String searchEmptyPromptTitle = 'Search your library';
  static const String searchEmptyPromptBody =
      'Find saved content by title, tag, collection or source.';
  static const String searchNoResultsTitle = 'No results found';
  static const String searchNoResultsBody =
      'Try different words or clear a filter.';
  static const String searchRemoveScopeTooltip = 'Remove collection filter';
  static const String searchSuggestionsTitle = 'Suggestions';
  static const String searchSuggestionsTags = 'TOP TAGS';
  static const String searchSuggestionsTypes = 'CONTENT TYPES';
}
