/// Strings for this part of the app. See `app_strings.dart` for the barrel.
abstract final class ItemActionStrings {
  // Item action menu (MOCKUP.md 4.16)
  static const String itemOptionsHeader = 'ITEM OPTIONS';
  static const String itemActionOpen = 'Open Content';
  static const String itemActionEdit = 'Edit Details';
  static const String itemActionRemoveFromCollection = 'Remove from Collection';
  static const String itemActionAddFavorite = 'Add to Favorites';
  static const String itemActionShare = 'Share';
  static const String itemActionDelete = 'Delete Content';

  // INVENTED (C2): item action feedback and confirmation copy.
  static const String itemActionRemoveFavorite = 'Remove from Favorites';
  static const String itemNoUrlMessage = 'This item has no link to open.';
  static const String itemOpenFailedMessage = 'Could not open the link.';
  static const String itemDeletedMessage = 'Deleted';
  static const String itemMovedMessage = 'Collection updated';
  static const String itemRemovedMessage = 'Removed from collection';
  static const String itemTagsSavedMessage = 'Tags updated';
  static const String itemDeleteTitle = 'Delete content?';
  static const String itemDeleteBody =
      'This item will be removed from your library.';
}
