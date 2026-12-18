import 'package:material_ui/material_ui.dart';

import '../../data/models/item_type.dart';
import '../constants/app_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Local placeholder thumbnail: a tinted block with the item type's icon.
///
/// The mockups draw SVG glyphs for every thumbnail (only one real photo exists
/// in the whole export), and this app is offline-first, so nothing is fetched.
/// Two placeholder tints: a primary tint for website/social/image/note
/// items and a neutral tint for article/video items.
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

  /// Delegates to the centralized [AppIcons.forItemType] mapping.
  static IconData iconFor(ItemType type) => AppIcons.forItemType(type);

  /// Types drawn on the neutral tint.
  ///
  /// The S01/S02 HTML uses the neutral tint for article and video, and the
  /// primary tint for website, social, image and note (MOCKUP.md 3.1 records
  /// that the export is not consistent about this; the S01/S02 pair is the one
  /// being built).
  static bool usesNeutralTint(ItemType type) =>
      type == ItemType.article || type == ItemType.video;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final bool neutral = usesNeutralTint(type);
    final Color background = neutral
        ? c.thumbnailNeutralBg
        : c.thumbnailPrimaryBg;
    final Color foreground = neutral
        ? c.thumbnailNeutralFg
        : c.thumbnailPrimaryFg;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: AppRadii.all(radius),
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
              right: AppSpacing.xxs,
              bottom: AppSpacing.xxs,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: foreground,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.x2),
                  child: Icon(badgeIcon, size: badgeIconSize, color: c.surface),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
