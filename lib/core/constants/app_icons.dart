import 'package:material_ui/material_ui.dart';

import '../../data/models/item_type.dart';

/// Single centralized mapping from mockup Material Symbols keys and [ItemType]
/// values to bundled Material [IconData].
///
/// Material Symbols Rounded is not bundled in `assets/fonts/`, so every
/// approximated icon is mapped here in one place rather than scattered across
/// screens or widgets.
abstract final class AppIcons {
  // --- B3 shared icon approximations (Material Symbols Rounded -> Material) ---
  static const IconData link = Icons.link;
  static const IconData editNote = Icons.edit_note;
  static const IconData addCircle = Icons.add_circle_outline;
  static const IconData add = Icons.add;
  static const IconData close = Icons.close;
  static const IconData autoAwesome = Icons.auto_awesome;
  static const IconData expandMore = Icons.expand_more;
  static const IconData unfoldMore = Icons.unfold_more;
  static const IconData contentPaste = Icons.content_paste;
  static const IconData contentPasteGo = Icons.content_paste_go;
  static const IconData label = Icons.label_outline;
  static const IconData bookmark = Icons.bookmark;
  static const IconData search = Icons.search;
  static const IconData cancel = Icons.cancel;
  static const IconData tune = Icons.tune;

  /// Sort control on narrow toolbars (icon-only state).
  static const IconData sort = Icons.sort;
  static const IconData check = Icons.check;
  static const IconData arrowBack = Icons.arrow_back;
  static const IconData arrowForward = Icons.arrow_forward;
  static const IconData folder = Icons.folder_outlined;
  static const IconData folderManaged = Icons.folder_special;
  static const IconData star = Icons.star;
  static const IconData starOutline = Icons.star_outline;
  static const IconData workspacePremium = Icons.workspace_premium;
  static const IconData verifiedUser = Icons.verified_user_outlined;
  static const IconData palette = Icons.palette_outlined;
  static const IconData cloudUpload = Icons.cloud_upload_outlined;
  static const IconData download = Icons.download_outlined;
  static const IconData driveFileMove = Icons.drive_file_move;
  static const IconData hardDrive = Icons.sd_storage_outlined;
  static const IconData clearCache = Icons.cleaning_services_outlined;
  static const IconData shield = Icons.shield_outlined;
  static const IconData database = Icons.storage_outlined;
  static const IconData notifications = Icons.notifications_outlined;
  static const IconData supportAgent = Icons.support_agent;
  static const IconData feedback = Icons.chat_bubble_outline;
  static const IconData info = Icons.info_outline;
  static const IconData chevronRight = Icons.chevron_right;
  static const IconData autoStories = Icons.auto_stories_outlined;
  static const IconData handyman = Icons.handyman;

  // --- B1/B2 icon moves (same glyphs, centralized B4) ---
  static const IconData folderOff = Icons.folder_off_outlined;
  static const IconData keyboardArrowDown = Icons.keyboard_arrow_down;
  static const IconData moreVert = Icons.more_vert;
  static const IconData share = Icons.share_outlined;
  static const IconData schedule = Icons.schedule;
  static const IconData bookmarkBorder = Icons.bookmark_border;
  static const IconData openInNew = Icons.open_in_new;
  static const IconData calendarToday = Icons.calendar_today_outlined;
  static const IconData deleteOutline = Icons.delete_outline;
  static const IconData viewList = Icons.view_list;
  static const IconData gridView = Icons.grid_view;
  static const IconData edit = Icons.edit_outlined;
  static const IconData folderDelete = Icons.folder_delete_outlined;
  static const IconData home = Icons.home_outlined;
  static const IconData homeFilled = Icons.home;
  static const IconData folderFilled = Icons.folder;
  static const IconData settingsOutlined = Icons.settings_outlined;
  static const IconData settings = Icons.settings;
  static const IconData chatBubbleOutline = Icons.chat_bubble_outline;
  static const IconData playCircleOutline = Icons.play_circle_outlined;
  static const IconData image = Icons.image;
  static const IconData article = Icons.article;
  static const IconData description = Icons.description;
  static const IconData moreHoriz = Icons.more_horiz;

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
