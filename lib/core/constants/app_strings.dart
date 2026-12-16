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

  // S03 Collections
  static const String collectionsTitle = 'Collections';
  static const String collectionsSubtitle = 'Organize everything your way.';
  static const String collectionsSearchHint = 'Search collections...';
  static const String collectionsStatLabel = 'COLLECTIONS';
  static const String collectionsFolderSingular = 'Folder';
  static const String collectionsFoldersPlural = 'Folders';
  static const String collectionsSavedItemsLabel = 'SAVED ITEMS';
  static const String collectionsItemsCapSuffix = 'Items';
  static const String collectionsMyCollections = 'My Collections';
  static const String collectionsSortLabel = 'Recently Updated';
  static const String collectionsCreateButton = 'Create Collection';
  static const String collectionsGridViewTooltip = 'Grid view';
  static const String collectionsListViewTooltip = 'List view';
  static const String collectionsMoreOptionsTooltip = 'More options';
  static const String collectionsItemSingular = 'item';

  // S04 Collection Details
  static const String collectionDetailsSavedItemsSuffix = 'saved items';
  static const String collectionDetailsSavedItemSingular = 'saved item';
  static const String collectionDetailsUpdatedRecently = 'Updated recently';
  static const String collectionDetailsAddContent = 'Add Content';
  static const String collectionDetailsShare = 'Share';
  static const String collectionDetailsSearchHint =
      'Search in this collection...';
  static const String collectionDetailsItemsHeading = 'Collection Items';
  static const String collectionDetailsEmptyTitle = 'Your collection is empty';
  static const String collectionDetailsEmptyBody =
      'Add saved content to keep everything organized in one place.';
  static const String collectionDetailsOptionsTooltip = 'Collection options';
  static const String collectionDetailsNotFound = 'Collection not found';
  static const String backTooltip = 'Go back';
  static const String metaSeparator = ' • ';
  static const String contentDetailsSavedPrefix = 'Saved';
  static const String contentDetailsValueDash = '-';
  static const String contentDetailsUrlScheme = 'https://';

  // Item action menu (MOCKUP.md 4.16)
  static const String itemOptionsHeader = 'ITEM OPTIONS';
  static const String itemActionOpen = 'Open Content';
  static const String itemActionEdit = 'Edit Details';
  static const String itemActionRemoveFromCollection =
      'Remove from Collection';
  static const String itemActionAddFavorite = 'Add to Favorites';
  static const String itemActionShare = 'Share';
  static const String itemActionDelete = 'Delete Content';

  // S08 Create Collection
  static const String createCollectionTitle = 'Create Collection';
  static const String createCollectionSubtitle =
      'Organize your saved content in one place.';
  static const String createCollectionNameLabel = 'Collection Name';
  static const String createCollectionNameRequired = '*';
  static const String createCollectionNameHint = 'Enter collection name';
  static const String createCollectionDescLabel = 'Description';
  static const String createCollectionOptional = '(optional)';
  static const String createCollectionDescHint =
      'Add a short description (optional)';
  static const String createCollectionIconLabel = 'Choose Collection Icon';
  static const String createCollectionCancel = 'Cancel';
  static const String createCollectionSubmit = 'Create Collection';
  static const String closeTooltip = 'Close dialog';

  // S05 Content Details
  static const String contentDetailsTitle = 'Content Details';
  static const String contentDetailsSubtitle = 'Your saved content.';
  static const String contentDetailsOpenOriginal = 'Open Original';
  static const String contentDetailsShare = 'Share';
  static const String contentDetailsFavoriteTooltip = 'Toggle favorite';
  static const String contentDetailsOrgHeader = 'ORGANIZATION';
  static const String contentDetailsOrgSubtitle = 'Organized in Library';
  static const String contentDetailsCollectionLabel = 'Collection';
  static const String contentDetailsUnfiled = 'Unfiled';
  static const String contentDetailsTagsLabel = 'Tags';
  static const String contentDetailsNoTags = 'No tags added';
  static const String contentDetailsEditAction = 'Edit';
  static const String contentDetailsSavedDateLabel = 'Saved Date';
  static const String contentDetailsMoreInfo = 'More Information';
  static const String contentDetailsOriginalUrl = 'Original URL';
  static const String contentDetailsNoUrl = 'Not applicable';
  static const String contentDetailsContentType = 'Content Type';
  static const String contentDetailsAutoDetectedSuffix = '(Auto-detected)';
  static const String contentDetailsDateAdded = 'Date Added';
  static const String contentDetailsLastUpdated = 'Last Updated';
  static const String contentDetailsSource = 'Source';
  static const String contentDetailsQuickActionsNote =
      'Quick actions available under More menu';
  static const String contentDetailsDelete = 'Delete';
  static const String contentDetailsNotFound = 'Content not found';
}
