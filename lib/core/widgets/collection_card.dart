import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../data/models/collection.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Maps a collection's `iconKey` to a Material icon.
IconData collectionIcon(String iconKey) {
  switch (iconKey) {
    case 'auto_stories':
      return Icons.auto_stories;
    case 'collections_bookmark':
      return Icons.collections_bookmark;
    case 'smart_display':
      return Icons.smart_display;
    case 'work':
      return Icons.work_outline;
    case 'palette':
      return Icons.palette_outlined;
    case 'star':
      return Icons.star_outline;
    case 'image':
      return Icons.image_outlined;
    case 'folder':
    default:
      return Icons.folder_outlined;
  }
}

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
    final bool sand = collection.iconKey == 'palette' ||
        collection.iconKey == 'smart_display';

    return Semantics(
      button: true,
      label: '${collection.name}, $itemCount ${AppStrings.itemsCountSemantics}',
      child: Material(
        color: c.surface,
        borderRadius: AppRadii.cardRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.cardRadius,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: AppRadii.cardRadius,
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: AppSpacing.collectionTileSize,
                  height: AppSpacing.collectionTileSize,
                  decoration: BoxDecoration(
                    color: sand ? c.thumbnailSandBg : c.thumbnailOliveBg,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Icon(
                    collectionIcon(collection.iconKey),
                    size: 20,
                    color: sand ? c.thumbnailSandFg : c.thumbnailOliveFg,
                  ),
                ),
                const SizedBox(width: 12),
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
                      const SizedBox(height: 2),
                      Text(
                        '$itemCount ${AppStrings.savedItemsSuffix}',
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
