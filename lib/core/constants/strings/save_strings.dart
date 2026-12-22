/// Strings for this part of the app. See `app_strings.dart` for the barrel.
abstract final class SaveStrings {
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
  static const String saveItemSavedSuffix = 'item saved';
  static const String saveItemsSavedSuffix = 'items saved';
  static const String saveCollectionEmptyTitle = 'Select a collection';
  static const String saveCollectionEmptySubtitle = 'No collection selected';
  static const String saveCreateCollection = 'Create Collection';
  static const String saveAddToFavorites = 'Add to Favorites';
  static const String saveTagsLabel = 'Tags';
  static const String saveAddTag = 'Add Tag';
  static const String saveToLibrary = 'Save to Library';
  static const String saveFavoriteTooltip = 'Add to Favorites';

  // INVENTED (C2): write flow copy for S06 (save, edit, duplicate, discard).
  static const String saveEditTitle = 'Edit details';
  static const String saveEditSubtitle = 'Update your saved content.';
  static const String saveChanges = 'Save Changes';
  static const String saveSavedMessage = 'Saved';
  static const String saveChangesSavedMessage = 'Saved changes';
  static const String saveDuplicateTitle = 'Already saved';
  static const String saveDuplicateBody =
      'You already saved this. Save anyway?';
  static const String saveDuplicateConfirm = 'Save Anyway';
  static const String saveDiscardTitle = 'Discard changes?';
  static const String saveDiscardBody = 'Your changes will not be saved.';
  static const String saveDiscardConfirm = 'Discard';
  static const String savePastedMessage = 'Pasted from clipboard';
  static const String saveClipboardEmpty = 'No link found in the clipboard.';
  static const String saveTypePickerTitle = 'Choose Content Type';
  static const String saveTitleErrorLabel = 'Title';
  static const String saveLinkFieldLabel = 'Link';
}
