/// Strings for this part of the app. See `app_strings.dart` for the barrel.
abstract final class HomeStrings {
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

  // INVENTED (C1)
  static const String homeEmptyRecentTitle = 'No saved content yet';
  static const String homeEmptyRecentBody =
      'Save links, posts, videos, notes and more. They will appear here.';
  static const String homeEmptyCollectionsTitle = 'No collections yet';
  static const String homeEmptyCollectionsBody =
      'Create a collection to group your saved content.';

  // INVENTED (C3): active type chip with no matching recent items.
  static const String homeFilterEmptyTitle = 'No matching saved content';
  static const String homeFilterEmptyBody =
      'Try another filter to see your saved content.';
}
