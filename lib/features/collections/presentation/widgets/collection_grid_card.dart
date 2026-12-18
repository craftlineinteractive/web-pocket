import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../data/models/collection.dart';
import '../../../../data/models/saved_item.dart';

/// Grid collection card for S03 (MOCKUP.md 4.7, S03 variant).
///
/// Displays a 96px cover preview derived from up to 2 preview items (or the
/// collection icon when empty), bottom-right derived count pill, title with
/// `more_vert`, 1-line description, divider, and `schedule` relative time.
class CollectionGridCard extends StatelessWidget {
  const CollectionGridCard({
    required this.collection,
    required this.itemCount,
    required this.previewItems,
    this.onTap,
    this.onMoreTap,
    super.key,
  });

  final Collection collection;
  final int itemCount;
  final List<SavedItem> previewItems;
  final VoidCallback? onTap;
  final VoidCallback? onMoreTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final bool sand = collection.iconKey == 'palette' ||
        collection.iconKey == 'smart_display';
    final String countText = itemCount == 1
        ? '$itemCount ${AppStrings.collectionsItemSingular}'
        : '$itemCount ${AppStrings.savedItemsSuffix}';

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
            decoration: BoxDecoration(
              borderRadius: AppRadii.largeCardRadius,
              border: appBorder(c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _CoverPreview(
                  collection: collection,
                  previewItems: previewItems,
                  countText: countText,
                  sand: sand,
                ),
                const SizedBox(height: 8),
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
                      tooltip: AppStrings.collectionsMoreOptionsTooltip,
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
                    style: context.text.bodySm.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                const Spacer(),
                Divider(height: 1, thickness: 1, color: c.divider),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Icon(AppIcons.schedule, size: 12, color: c.textTertiary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        collection.updatedAtLabel,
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
    required this.previewItems,
    required this.countText,
    required this.sand,
  });

  final Collection collection;
  final List<SavedItem> previewItems;
  final String countText;
  final bool sand;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color pillBg = sand ? c.thumbnailSandBg : c.primaryContainer;
    final Color pillFg = sand ? c.thumbnailSandFg : c.primary;

    return Container(
      height: 88,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: AppRadii.cardRadius,
        border: appBorder(c.border.withValues(alpha: 0.6)),
      ),
      child: Stack(
        children: <Widget>[
          Center(
            child: previewItems.length >= 2
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _MiniTypeTile(
                        icon: AppIcons.forItemType(previewItems[0].type),
                        fg: c.primary,
                      ),
                      const SizedBox(width: 6),
                      _MiniTypeTile(
                        icon: AppIcons.forItemType(previewItems[1].type),
                        fg: c.textSecondary,
                      ),
                    ],
                  )
                : Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: AppRadii.cardRadius,
                      border: appBorder(c.border),
                    ),
                    child: Icon(
                      AppIcons.forCollection(collection.iconKey),
                      size: 22,
                      color: sand ? c.thumbnailSandFg : c.thumbnailOliveFg,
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
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadii.chipRadius,
        border: appBorder(c.border),
      ),
      child: Icon(icon, size: 16, color: fg),
    );
  }
}
