import 'package:material_ui/material_ui.dart';

import '../../data/models/item_type.dart';

/// Single centralized mapping from mockup Material Symbols keys and [ItemType]
/// values to bundled Material [IconData].
///
/// Material Symbols Rounded is not bundled in `assets/fonts/`, so every
/// approximated icon is mapped here in one place rather than scattered across
/// screens or widgets.
abstract final class AppIcons {
  /// Ordered icon keys displayed in the S08 Create Collection icon picker.
  static const List<String> collectionPickerKeys = <String>[
    'folder',
    'auto_stories',
    'star',
    'image',
    'smart_display',
    'work',
  ];

  /// Semantic accessibility labels for [collectionPickerKeys].
  static String collectionPickerLabel(String iconKey) {
    switch (iconKey) {
      case 'auto_stories':
        return 'Book';
      case 'star':
        return 'Star';
      case 'image':
        return 'Image';
      case 'smart_display':
        return 'Video';
      case 'work':
        return 'Work';
      case 'folder':
      default:
        return 'Folder';
    }
  }

  /// Maps a collection's `iconKey` to a Material icon.
  static IconData forCollection(String iconKey, {bool filled = false}) {
    switch (iconKey) {
      case 'auto_stories':
        return filled ? Icons.auto_stories : Icons.auto_stories_outlined;
      case 'collections_bookmark':
        return filled
            ? Icons.collections_bookmark
            : Icons.collections_bookmark_outlined;
      case 'smart_display':
        return filled ? Icons.smart_display : Icons.smart_display_outlined;
      case 'work':
        return filled ? Icons.work : Icons.work_outline;
      case 'palette':
        return filled ? Icons.palette : Icons.palette_outlined;
      case 'star':
        return filled ? Icons.star : Icons.star_outline;
      case 'image':
        return filled ? Icons.image : Icons.image_outlined;
      case 'edit_note':
        return Icons.edit_note;
      case 'lightbulb':
        return filled ? Icons.lightbulb : Icons.lightbulb_outline;
      case 'folder':
      default:
        return filled ? Icons.folder : Icons.folder_outlined;
    }
  }

  /// Maps an [ItemType] to a Material icon.
  static IconData forItemType(ItemType type) {
    switch (type) {
      case ItemType.website:
        return Icons.public;
      case ItemType.social:
        return Icons.chat_bubble;
      case ItemType.video:
        return Icons.play_circle;
      case ItemType.image:
        return Icons.image;
      case ItemType.article:
        return Icons.description;
      case ItemType.note:
        return Icons.edit_note;
      case ItemType.custom:
        return Icons.more_horiz;
    }
  }
}
