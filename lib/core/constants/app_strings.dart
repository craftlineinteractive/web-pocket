/// Every visible static string in the app.
///
/// Screen widgets must not contain literal copy; they reference these.
abstract final class AppStrings {
  // App
  static const String appTitle = 'Web Pocket';

  // Shell / bottom navigation (MOCKUP.md 4.1)
  static const String navHome = 'Home';
  static const String navSaved = 'Saved';
  static const String navCollections = 'Collections';
  static const String navSettings = 'Settings';

  // S01 Home
  static const String homeTitle = 'Your Library';
  static const String homeSubtitle = 'Everything you save, in one place.';
  static const String homeSearchHint = 'Search saved content...';
  static const String homeSaveButton = 'Save New Content';
  static const String homeSaveHelper =
      'Save links, posts, videos, notes and more.';
  static const String homeRecentlySaved = 'Recently Saved';
  static const String homeMyCollections = 'My Collections';
  static const String seeAll = 'See All';

  // S02 Saved
  static const String savedTitle = 'Saved';
  static const String savedSubtitle = "Everything you've collected.";
  static const String savedSearchHint = 'Search your saved content...';
  static const String savedAllSaved = 'All Saved';
  static const String savedSortLabel = 'Recently Saved';
  static const String savedItemsSuffix = 'items';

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
  static const String itemsCountSemantics = 'items';
}
