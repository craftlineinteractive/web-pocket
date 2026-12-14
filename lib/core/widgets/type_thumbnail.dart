import 'package:material_ui/material_ui.dart';

import '../../data/models/item_type.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Local placeholder thumbnail: a tinted block with the item type's icon.
///
/// The mockups draw SVG glyphs for every thumbnail (only one real photo exists
/// in the whole export), and this app is offline-first, so nothing is fetched.
/// Colors follow MOCKUP.md 3.1: olive tiles for article/note/social/image,
/// sand tiles for website/video.
class TypeThumbnail extends StatelessWidget {
  const TypeThumbnail({
    required this.type,
    this.size = AppSpacing.thumbnailSize,
    this.radius = AppRadii.sm,
    this.iconSize = 24,
    this.badgeIcon,
    this.badgeIconSize = 11,
    super.key,
  });

  final ItemType type;
  final double size;
  final double radius;
  final double iconSize;

  /// Optional small round type badge in the bottom-right corner.
  final IconData? badgeIcon;
  final double badgeIconSize;

  /// Material Symbols are not bundled as a font, so map to Material icons.
  static IconData iconFor(ItemType type) {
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

  /// Types drawn on the sand tint.
  ///
  /// The S01/S02 HTML uses sand for article and video, and olive for website,
  /// social, image and note (MOCKUP.md 3.1 records that the export is not
  /// consistent about this; the S01/S02 pair is the one being built).
  static bool _usesSandTint(ItemType type) =>
      type == ItemType.article || type == ItemType.video;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final bool sand = _usesSandTint(type);
    final Color background = sand ? c.thumbnailSandBg : c.thumbnailOliveBg;
    final Color foreground = sand ? c.thumbnailSandFg : c.thumbnailOliveFg;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: c.border.withValues(alpha: 0.5)),
            ),
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(iconFor(type), size: iconSize, color: foreground),
            ),
          ),
          if (badgeIcon != null)
            Positioned(
              right: 4,
              bottom: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: foreground,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    badgeIcon,
                    size: badgeIconSize,
                    color: c.surface,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
