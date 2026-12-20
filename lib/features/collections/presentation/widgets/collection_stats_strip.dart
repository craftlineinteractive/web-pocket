import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Overview stat strip on S03 Collections: total folders and total saved items.
///
/// Counts are passed in from `LibraryTotals` (SQL), never hardcoded. Uses Light
/// copy ("COLLECTIONS / N Folders", "SAVED ITEMS / N Items") and Light's
/// primary/neutral tile tint pairing.
class CollectionStatsStrip extends StatelessWidget {
  const CollectionStatsStrip({
    required this.collectionCount,
    required this.itemCount,
    super.key,
  });

  final int collectionCount;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final String foldersValue = collectionCount == 1
        ? '$collectionCount ${CollectionsStrings.collectionsFolderSingular}'
        : '$collectionCount ${CollectionsStrings.collectionsFoldersPlural}';
    final String itemsValue = itemCount == 1
        ? '$itemCount ${CollectionsStrings.collectionsItemSingular}'
        : '$itemCount ${CollectionsStrings.collectionsItemsCapSuffix}';

    return Row(
      children: <Widget>[
        Expanded(
          child: _StatCard(
            icon: AppIcons.folder,
            iconBg: c.thumbnailPrimaryBg,
            iconFg: c.thumbnailPrimaryFg,
            label: CollectionsStrings.collectionsStatLabel,
            value: foldersValue,
          ),
        ),
        const SizedBox(width: AppSpacing.x10),
        Expanded(
          child: _StatCard(
            icon: AppIcons.bookmarkBorder,
            iconBg: c.thumbnailNeutralBg,
            iconFg: c.thumbnailNeutralFg,
            label: CollectionsStrings.collectionsSavedItemsLabel,
            value: itemsValue,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.x10,
      ),
      decoration: appCardDecoration(context, color: c.surfaceAlt),
      child: Row(
        children: <Widget>[
          Container(
            width: AppSpacing.statIconSize,
            height: AppSpacing.statIconSize,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: AppRadii.chipRadius,
            ),
            child: Icon(icon, size: 16, color: iconFg),
          ),
          const SizedBox(width: AppSpacing.x10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.uppercaseLabel.copyWith(
                    color: c.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelSm.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
