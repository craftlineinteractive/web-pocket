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
/// neutral surfaceAlt pair or a tinted olive/sand pair.
class TypeBadge extends StatelessWidget {
  const TypeBadge({required this.type, this.tinted = true, super.key});

  final ItemType type;

  /// S01/S02 use the tinted variant; S07 results use the neutral one.
  final bool tinted;

  /// Singular label used by S07 result badges ("IMAGE" rather than "Images").
  static String shortLabelFor(ItemType type) =>
      type == ItemType.image ? AppStrings.typeImageSingular : labelFor(type);

  static String labelFor(ItemType type) {
    switch (type) {
      case ItemType.website:
        return AppStrings.typeWebsite;
      case ItemType.social:
        return AppStrings.typeSocial;
      case ItemType.video:
        return AppStrings.typeVideo;
      case ItemType.image:
        return AppStrings.typeImage;
      case ItemType.article:
        return AppStrings.typeArticle;
      case ItemType.note:
        return AppStrings.typeNote;
      case ItemType.custom:
        return AppStrings.typeCustom;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final bool sand =
        type == ItemType.article || type == ItemType.video;
    final Color background =
        tinted ? (sand ? c.thumbnailSandBg : c.thumbnailOliveBg) : c.surfaceAlt;
    final Color foreground = tinted
        ? (sand ? c.thumbnailSandFg : c.thumbnailOliveFg)
        : c.textSecondary;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadii.tinyRadius,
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
