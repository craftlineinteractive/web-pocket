import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../data/models/item_type.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The small type label shown under a saved item's title
/// ("Social Post", "Article", "Website"...).
///
/// MOCKUP.md 4.8: 11px medium, 6px horizontal padding, 4px radius, either a
/// neutral surfaceAlt pair or a per-type tinted pair (see AppColors).
class TypeBadge extends StatelessWidget {
  const TypeBadge({required this.type, this.tinted = true, super.key});

  final ItemType type;

  /// S01/S02 use the tinted variant; S07 results use the neutral one.
  final bool tinted;

  /// Singular label used by S07 result badges ("IMAGE" rather than "Images").
  static String shortLabelFor(ItemType type) =>
      type == ItemType.image ? SharedStrings.typeImageSingular : labelFor(type);

  static String labelFor(ItemType type) {
    switch (type) {
      case ItemType.website:
        return SharedStrings.typeWebsite;
      case ItemType.social:
        return SharedStrings.typeSocial;
      case ItemType.video:
        return SharedStrings.typeVideo;
      case ItemType.image:
        return SharedStrings.typeImage;
      case ItemType.article:
        return SharedStrings.typeArticle;
      case ItemType.note:
        return SharedStrings.typeNote;
      case ItemType.custom:
        return SharedStrings.typeCustom;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color background;
    final Color foreground;
    if (!tinted) {
      background = c.surfaceAlt;
      foreground = c.textSecondary;
    } else {
      switch (type) {
        case ItemType.website:
          background = c.typeWebsiteBg;
          foreground = c.typeWebsiteFg;
        case ItemType.social:
          background = c.typeSocialBg;
          foreground = c.typeSocialFg;
        case ItemType.video:
          background = c.typeVideoBg;
          foreground = c.typeVideoFg;
        case ItemType.image:
          background = c.typeImageBg;
          foreground = c.typeImageFg;
        case ItemType.article:
          background = c.typeArticleBg;
          foreground = c.typeArticleFg;
        case ItemType.note:
          background = c.typeNoteBg;
          foreground = c.typeNoteFg;
        case ItemType.custom:
          background = c.typeCustomBg;
          foreground = c.typeCustomFg;
      }
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x6,
          vertical: AppSpacing.x2,
        ),
        child: Text(
          labelFor(type),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.badge.copyWith(color: foreground),
        ),
      ),
    );
  }
}
