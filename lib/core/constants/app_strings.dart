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

  /// Tooltip of the icon-only sort control on narrow toolbars.
  static const String sortTooltip = 'Sort';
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
  static const String dateTimeSeparator = ' · ';

  // Item action menu (MOCKUP.md 4.16)
  static const String itemOptionsHeader = 'ITEM OPTIONS';
  static const String itemActionOpen = 'Open Content';
  static const String itemActionEdit = 'Edit Details';
  static const String itemActionRemoveFromCollection = 'Remove from Collection';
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

  // Shared B3
  static const String clearSearchTooltip = 'Clear search';
  static const String typeImageSingular = 'Image';

  // S06 Save New Content
  static const String saveTitle = 'Save Content';
  static const String saveSubtitle = 'Keep anything worth saving.';
  static const String saveTypePrompt = 'What would you like to save?';
  static const String saveTypeLink = 'Link';
  static const String saveTypeNote = 'Note';
  static const String saveTypeCustom = 'Custom';
  static const String saveAddLinkTitle = 'Add a Link';
  static const String saveAddLinkHelper =
      'Paste a link from any website or social platform.';
  static const String saveUrlHint = 'Paste your URL here...';
  static const String saveUrlInitial = 'https://designsystems.io/foundations';
  static const String savePaste = 'Paste';
  static const String savePasteClipboard = 'Paste from Clipboard';
  static const String savePasteHelper = 'Websites, posts, articles & more';
  static const String saveContentTypeLabel = 'Content Type';
  static const String saveContentTypeAutomatic = 'Automatic';
  static const String saveContentTypeBadge = 'Article / Guide';
  static const String saveContentTypeHelper =
      'Automatically classified into Website, Social, Video, Image, '
      'Article, or Other.';
  static const String saveAdditionalDetails = 'Additional Details';
  static const String saveTitleLabel = 'Title';
  static const String saveTitleHint = 'Enter content title';
  static const String saveTitleInitial = 'Color Tokens & Semantic Palettes';
  static const String saveDescriptionLabel = 'Description';
  static const String saveDescriptionHint =
      'Add a short description (optional)';
  static const String saveDescriptionInitial =
      'Practical architecture for multi-theme digital utilities.';
  static const String saveToCollection = 'Save To Collection';
  static const String saveItemsSavedSuffix = 'items saved';
  static const String saveCollectionEmptyTitle = 'Select a collection';
  static const String saveCollectionEmptySubtitle = 'No collection selected';
  static const String saveCreateCollection = 'Create Collection';
  static const String saveAddToFavorites = 'Add to Favorites';
  static const String saveTagsLabel = 'Tags';
  static const String saveAddTag = 'Add Tag';
  static const String saveToLibrary = 'Save to Library';
  static const String saveFavoriteTooltip = 'Add to Favorites';

  // S07 Search
  static const String searchHint = 'Search anything...';
  static const String searchInitialQuery = 'design';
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

  // S09 Settings
  static const String settingsSubtitle = 'Customize your experience.';
  static const String settingsSectionAppearance = 'APPEARANCE';
  static const String settingsSectionDataStorage = 'DATA & STORAGE';
  static const String settingsSectionPrivacy = 'PRIVACY & SECURITY';
  static const String settingsSectionNotifications = 'NOTIFICATIONS';
  static const String settingsSectionSupport = 'SUPPORT & INFORMATION';
  static const String settingsTheme = 'Theme';
  static const String settingsThemeSubtitle =
      'Choose how the application looks.';
  static const String settingsAppAppearance = 'App Appearance';
  static const String settingsAppAppearanceSubtitle =
      'Customize your visual experience.';
  static const String settingsBackup = 'Backup & Restore';
  static const String settingsBackupSubtitle =
      'Back up and restore your saved content.';
  static const String settingsImport = 'Import Content';
  static const String settingsImportSubtitle =
      'Import previously saved content.';
  static const String settingsExport = 'Export Content';
  static const String settingsExportSubtitle = 'Export your saved content.';
  static const String settingsStorage = 'Storage Management';
  static const String settingsStorageSubtitle =
      'View and manage application storage.';
  static const String settingsClearCache = 'Clear Cache';
  static const String settingsClearCacheSubtitle =
      'Remove temporary cached files.';
  static const String settingsPrivacy = 'Privacy';
  static const String settingsPrivacySubtitle = 'Manage privacy preferences.';
  static const String settingsPermissions = 'Permissions';
  static const String settingsPermissionsSubtitle =
      'Manage application permissions.';
  static const String settingsDataManagement = 'Data Management';
  static const String settingsDataManagementSubtitle =
      'Manage your locally stored content.';
  static const String settingsNotificationsRow = 'Notifications';
  static const String settingsNotificationsSubtitle =
      'Manage application notifications.';
  static const String settingsHelp = 'Help & Support';
  static const String settingsHelpSubtitle =
      'Get help with using the application.';
  static const String settingsFeedback = 'Send Feedback';
  static const String settingsFeedbackSubtitle =
      'Share suggestions or report a problem.';
  static const String settingsRate = 'Rate This App';
  static const String settingsRateSubtitle = 'Share your experience.';
  static const String settingsAbout = 'About';
  static const String settingsAboutSubtitle =
      'Application information and version details.';

  // S10 Subscription
  static const String proRestorePurchases = 'Restore Purchases';
  static const String proHeroTitle = 'Get More From Your Library';
  static const String proHeroSubtitle =
      'Enjoy more flexibility and better ways to save and organize your '
      'favorite content.';
  static const String proBenefitsHeader = 'YOUR PRO BENEFITS';
  static const String proBenefitRoomTitle = 'More Room for Your Library';
  static const String proBenefitRoomDesc =
      'More flexibility for keeping saved content organized.';
  static const String proBenefitOrgTitle = 'Better Content Organization';
  static const String proBenefitOrgDesc =
      'More ways to manage your saved information.';
  static const String proBenefitToolsTitle = 'Additional Library Tools';
  static const String proBenefitToolsDesc =
      'More control over managing your personal collection.';
  static const String proChoosePlan = 'CHOOSE YOUR PLAN';
  static const String proCancelAnytime = 'Cancel anytime';
  static const String proPopular = 'POPULAR';
  static const String proYearlyTitle = 'Yearly';
  static const String proBullet = '•';
  static const String proYearlyPeriod = 'Every year';
  static const String proYearlyBilled = 'Billed annually';
  static const String proMonthlyTitle = 'Monthly';
  static const String proMonthlyPeriod = 'Every month';
  static const String proMonthlyBilled = 'Billed monthly';
  static const String proGooglePlay = 'Google Play';
  static const String proContinue = 'Continue';
  static const String proBillingNote =
      'Subscription billing is handled through Google Play.';
  static const String proRenewalNote =
      'Subscription renews automatically unless cancelled according to the '
      'applicable subscription terms.';
  static const String proTerms = 'Terms of Service';
  static const String proPrivacy = 'Privacy Policy';
  // Time labels (lib/core/utils/time_label.dart)
  static const String timeJustNow = 'Just now';
  static const String timeYesterday = 'Yesterday';
  static const String timeOneWeekAgo = '1 week ago';

  // INVENTED (C1): loading error message for database-backed screens.
  static const String loadError = 'Could not load your library.';

  // INVENTED (C1): first-run empty states for S01, S02 and S03.
  static const String homeEmptyRecentTitle = 'No saved content yet';
  static const String homeEmptyRecentBody =
      'Save links, posts, videos, notes and more. They will appear here.';
  static const String homeEmptyCollectionsTitle = 'No collections yet';
  static const String homeEmptyCollectionsBody =
      'Create a collection to group your saved content.';
  static const String savedEmptyTitle = 'Nothing saved yet';
  static const String savedEmptyBody =
      'Content you save will appear here, ready to organize.';
  static const String collectionsEmptyTitle = 'No collections yet';
  static const String collectionsEmptyBody =
      'Create a collection to organize your saved content.';
}
