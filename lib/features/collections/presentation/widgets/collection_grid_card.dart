import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/plural.dart';
import '../../../../core/utils/time_label.dart';
import '../../../../data/models/collection.dart';
import '../../../../data/models/item_type.dart';

/// Grid collection card for S03 (MOCKUP.md 4.7, S03 variant).
///
/// Displays a 96px cover preview derived from up to 2 preview item types (or
/// the collection icon when empty), bottom-right derived count pill, title
/// with `more_vert`, 1-line description, divider, and `schedule` relative
/// time.
class CollectionGridCard extends StatelessWidget {
  const CollectionGridCard({
    required this.collection,
    required this.itemCount,
    required this.previewTypes,
    this.onTap,
    this.onMoreTap,
    super.key,
  });

  final Collection collection;
  final int itemCount;
  final List<ItemType> previewTypes;
  final VoidCallback? onTap;
  final VoidCallback? onMoreTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final bool neutral =
        collection.iconKey == 'palette' ||
        collection.iconKey == 'smart_display';
    final String countText = pluralCount(
      itemCount,
      CollectionsStrings.collectionsItemSingular,
      SavedStrings.savedItemsSuffix,
    );

    return Semantics(
      button: true,
      label: '${collection.name}, $countText',
      child: Material(
        color: c.surface,
        borderRadius: AppRadii.largeCardRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.largeCardRadius,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: appCardDecoration(
              context,
              radius: AppRadii.largeCardRadius,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _CoverPreview(
                  collection: collection,
                  previewTypes: previewTypes,
                  countText: countText,
                  neutral: neutral,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        collection.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.collectionTitle.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onMoreTap,
                      tooltip: CollectionsStrings.collectionsMoreOptionsTooltip,
                      iconSize: 18,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: AppSpacing.minTapTarget,
                        minHeight: AppSpacing.minTapTarget,
                      ),
                      visualDensity: VisualDensity.compact,
                      icon: Icon(AppIcons.moreVert, color: c.textTertiary),
                    ),
                  ],
                ),
                if (collection.description != null &&
                    collection.description!.isNotEmpty)
                  Text(
                    collection.description!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySm.copyWith(color: c.textSecondary),
                  ),
                const Spacer(),
                Divider(
                  height: AppSpacing.hairline,
                  thickness: AppSpacing.dividerThickness,
                  color: c.divider,
                ),
                const SizedBox(height: AppSpacing.x6),
                Row(
                  children: <Widget>[
                    Icon(AppIcons.schedule, size: 12, color: c.textTertiary),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        formatTimeLabel(collection.updatedAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.meta.copyWith(
                          color: c.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CoverPreview extends StatelessWidget {
  const _CoverPreview({
    required this.collection,
    required this.previewTypes,
    required this.countText,
    required this.neutral,
  });

  final Collection collection;
  final List<ItemType> previewTypes;
  final String countText;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color pillBg = neutral ? c.thumbnailNeutralBg : c.primaryContainer;
    final Color pillFg = neutral ? c.thumbnailNeutralFg : c.primary;

    return Container(
      height: AppSpacing.gridCardHeight,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: AppRadii.cardRadius,
      ),
      child: Stack(
        children: <Widget>[
          Center(
            child: previewTypes.length >= 2
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _MiniTypeTile(
                        icon: AppIcons.forItemType(previewTypes[0]),
                        fg: c.primary,
                      ),
                      const SizedBox(width: AppSpacing.x6),
                      _MiniTypeTile(
                        icon: AppIcons.forItemType(previewTypes[1]),
                        fg: c.textSecondary,
                      ),
                    ],
                  )
                : Container(
                    width: AppSpacing.iconWellSize,
                    height: AppSpacing.iconWellSize,
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: AppRadii.cardRadius,
                      border: appBorder(c.border),
                    ),
                    child: Icon(
                      AppIcons.forCollection(collection.iconKey),
                      size: 22,
                      color: neutral
                          ? c.thumbnailNeutralFg
                          : c.thumbnailPrimaryFg,
                    ),
                  ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.x6,
                vertical: AppSpacing.x2,
              ),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: AppRadii.pillRadius,
              ),
              child: Text(
                countText,
                maxLines: 1,
                style: context.text.overlineBadge.copyWith(color: pillFg),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniTypeTile extends StatelessWidget {
  const _MiniTypeTile({required this.icon, required this.fg});

  final IconData icon;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      width: AppSpacing.badgeSize,
      height: AppSpacing.badgeSize,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadii.chipRadius,
        border: appBorder(c.border),
      ),
      child: Icon(icon, size: 16, color: fg),
    );
  }
}
