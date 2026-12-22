import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/collection.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/plural.dart';

/// Maps a collection's `iconKey` to a Material icon via [AppIcons].
IconData collectionIcon(String iconKey) => AppIcons.forCollection(iconKey);

/// Compact collection card used on S01: 40px icon tile, name, item count.
///
/// MOCKUP.md 4.7 (S01 variant). The S03 grid variant is not built in this
/// batch because S03 is not in scope.
class CollectionCard extends StatelessWidget {
  const CollectionCard({
    required this.collection,
    required this.itemCount,
    this.onTap,
    super.key,
  });

  final Collection collection;
  final int itemCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final bool neutral =
        collection.iconKey == 'palette' ||
        collection.iconKey == 'smart_display';

    final String countLabel = pluralCount(
      itemCount,
      SharedStrings.itemsCountSingular,
      SharedStrings.itemsCountSemantics,
    );

    return Semantics(
      button: true,
      label: '${collection.name}, $countLabel',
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
            child: Row(
              children: <Widget>[
                Container(
                  width: AppSpacing.collectionTileSize,
                  height: AppSpacing.collectionTileSize,
                  decoration: BoxDecoration(
                    color: neutral
                        ? c.thumbnailNeutralBg
                        : c.thumbnailPrimaryBg,
                    borderRadius: AppRadii.chipRadius,
                  ),
                  child: Icon(
                    collectionIcon(collection.iconKey),
                    size: 20,
                    color: neutral
                        ? c.thumbnailNeutralFg
                        : c.thumbnailPrimaryFg,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        collection.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelSm.copyWith(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x2),
                      Text(
                        countLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.meta.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
