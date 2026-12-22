/// Strings for this part of the app. See `app_strings.dart` for the barrel.
abstract final class SettingsStrings {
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

  // INVENTED (C4): theme sheet option labels.
  static const String settingsThemeSystem = 'System Default';
  static const String settingsThemeLight = 'Light';
  static const String settingsThemeDark = 'Dark';

  // INVENTED (C4): backup sheet, export/import feedback and import result.
  static const String settingsBackupSheetSubtitle =
      'Export your library to a file or import a backup.';
  static const String settingsBackupExportAction = 'Export Backup';
  static const String settingsBackupImportAction = 'Import Backup';
  static const String settingsBackupNote =
      'Backups include items, collections and tags. Settings and search history are not included.';
  static const String settingsBackupFileNotice =
      'The backup file is plain, unencrypted JSON. It contains all your saved content. Store it safely.';
  static const String settingsBackupExportSuccess = 'Backup saved.';
  static const String settingsBackupImportTitle = 'Import complete';
  static const String settingsBackupImportSubtitle =
      'Your backup was merged with your library.';
  static const String settingsBackupImportAdded = 'Items added';
  static const String settingsBackupImportDuplicates = 'Duplicates skipped';
  static const String settingsBackupImportInvalid = 'Invalid records skipped';
  static const String settingsBackupImportCollections = 'Collections created';
  static const String settingsBackupImportTags = 'Tags created';
  static const String settingsBackupImportDone = 'Done';
  static const String settingsBackupErrorCorrupt =
      'This file is not a valid backup. Nothing was imported.';
  static const String settingsBackupErrorWrongFormat =
      'This is not a Web Pocket backup file.';
  static const String settingsBackupErrorNewer =
      'This backup needs a newer version of Web Pocket. Nothing was imported.';
  static const String settingsBackupErrorUnsupported =
      'This backup format is not supported. Nothing was imported.';
  static const String settingsBackupErrorTooLarge =
      'This file is larger than 50 MB. Nothing was imported.';
  static const String settingsBackupErrorWrite =
      'Could not save the backup file.';
  static const String settingsBackupErrorGeneric =
      'Something went wrong. Nothing was imported.';

  // INVENTED (C4): storage sheet.
  static const String settingsStorageSheetSubtitle =
      'Local data stored on this device.';
  static const String settingsStorageDatabase = 'Database';
  static const String settingsStorageCache = 'Cache';
  static const String settingsStorageItems = 'Items';
  static const String settingsStorageCollections = 'Collections';
  static const String settingsStorageTags = 'Tags';
  static const String settingsStorageNone = '—';
  static const String settingsStorageFileDb = 'db';
  static const String settingsStorageFileWal = 'WAL';
  static const String settingsStorageFileShm = 'SHM';
  static String settingsStorageDatabaseParts(
    String db,
    String wal,
    String shm,
  ) => '$settingsStorageFileDb $db · $settingsStorageFileWal $wal · '
      '$settingsStorageFileShm $shm';

  // INVENTED (C4): clear cache confirm and feedback.
  static const String settingsClearCacheConfirmTitle = 'Clear cache?';
  static String settingsClearCacheConfirmBody(String size) =>
      'Temporary files ($size) will be removed. Your saved content is not affected.';
  static const String settingsClearCacheConfirmAction = 'Clear';
  static const String settingsClearCacheEmpty = 'Cache is already empty.';
  static const String settingsClearCacheDone = 'Cache cleared.';
  static const String settingsClearCacheFailed =
      'Could not clear all cached files.';

  // INVENTED (C4): data management sheet and delete-all confirm.
  static const String settingsDataManagementNote =
      'Delete all saved items, collections, tags and search history from this device. Your settings are kept.';
  static const String settingsDataManagementDeleteAction = 'Delete All Data';
  static const String settingsDataManagementDeleteTitle = 'Delete all data?';
  static const String settingsDataManagementDeleteBody =
      'This permanently deletes all saved items, collections, tags and search history from this device. This cannot be undone. Export a backup first if you want to keep your data.';
  static const String settingsDataManagementDeleteConfirm = 'Delete All';
  static const String settingsDataManagementDeleted = 'All data deleted.';
  static const String settingsDataManagementDeleteFailed =
      'Could not delete all data.';

  // Version label built from the real app version (package_info_plus).
  static String settingsVersion(String version) => 'Version $version';

  // INVENTED (C4): info sheets and external links.
  static const String settingsNotAvailable = 'Not available yet';
  static const String settingsLinkFailed = 'Could not open the link.';
  static const String settingsHelpCenter = 'Help center';
  static const String settingsEmailSupport = 'Email support';
  static const String settingsPrivacyFactLocal =
      'Saved items, collections, tags and search history stay in the local database on this device.';
  static const String settingsPrivacyFactNoAccount =
      'There is no account, no analytics and no advertising.';
  static const String settingsPrivacyFactNoNetwork =
      'The app does not request the Android Internet permission and makes no network requests.';
  static const String settingsPrivacyFactBackup =
      'A backup is written only to the file location you choose in the system file picker.';
  static const String settingsPrivacyFactExternal =
      'Opening a saved item or a support link hands it to another app.';
  static const String settingsPrivacyPolicyLabel = 'Privacy policy';
  static const String settingsPermissionsNote =
      'Web Pocket requests no Android permissions.';
  static const String settingsPermissionsInternet = 'Internet';
  static const String settingsPermissionsStorage = 'Storage';
  static const String settingsPermissionsLocation = 'Location';
  static const String settingsPermissionsCamera = 'Camera';
  static const String settingsPermissionsMicrophone = 'Microphone';
  static const String settingsPermissionsNotifications = 'Notifications';
  static const String settingsPermissionsNotRequested = 'Not requested';
  static const String settingsFeedbackNote =
      'Send feedback from your email app.';
  static const String settingsAboutAppName = 'Application';
  static const String settingsAboutVersion = 'Version';
  static const String settingsAboutBuild = 'Build';
  static const String settingsAboutLicenses = 'Open source licenses';
}
