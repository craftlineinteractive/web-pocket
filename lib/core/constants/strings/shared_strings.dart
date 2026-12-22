/// Strings for this part of the app. See `app_strings.dart` for the barrel.
abstract final class SharedStrings {
  // App
  static const String appTitle = 'Web Pocket';

  // Shell / bottom navigation (MOCKUP.md 4.1)
  static const String navHome = 'Home';
  static const String navSaved = 'Saved';
  static const String navCollections = 'Collections';
  static const String navSettings = 'Settings';

  // Filter chips (MOCKUP.md 4.5)
  static const String filterAll = 'All';
  static const String filterLinks = 'Links';
  static const String filterSocial = 'Social';
  static const String filterVideos = 'Videos';
  static const String filterImages = 'Images';
  static const String filterArticles = 'Articles';
  static const String filterNotes = 'Notes';
  static const String filterOther = 'Other';

  // Content type labels (badge text)
  static const String typeWebsite = 'Website';
  static const String typeSocial = 'Social Post';
  static const String typeVideo = 'Video';
  static const String typeImage = 'Images';
  static const String typeArticle = 'Article';
  static const String typeNote = 'Note';
  static const String typeCustom = 'Other';

  // Shared components
  static const String goPro = 'Go Pro';
  static const String itemActionsTooltip = 'Item actions';
  static const String filterTooltip = 'Filters';
  static const String searchTooltip = 'Search';
  static const String savedPrefix = 'Saved';

  // Placeholders
  static const String comingSoon = 'Coming soon';

  // Semantics
  static const String collectionCardSemantics = 'Collection';
  static const String itemsCountSingular = 'item';
  static const String itemsCountSemantics = 'items';

  // Shared B3
  static const String clearSearchTooltip = 'Clear search';
  static const String typeImageSingular = 'Image';

  // Time labels (lib/core/utils/time_label.dart)
  static const String timeJustNow = 'Just now';
  static const String timeYesterday = 'Yesterday';
  static const String timeOneWeekAgo = '1 week ago';

  // INVENTED (C1)
  static const String loadError = 'Could not load your library.';

  // INVENTED (C2): shared dialog / feedback copy.
  static const String cancelLabel = 'Cancel';

  // INVENTED (C3): sort option sheet title.
  static const String sortSheetTitle = 'Sort by';
}
