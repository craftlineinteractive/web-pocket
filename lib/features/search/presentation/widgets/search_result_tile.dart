import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/type_badge.dart';
import '../../../../data/models/saved_item.dart';

/// S07 result row: 40px type tile, 14px semibold title, uppercase type badge
/// and a one-line source, in a 12px-radius surface card.
class SearchResultTile extends StatelessWidget {
  const SearchResultTile({
    required this.item,
    this.onTap,
    this.onMorePressed,
    super.key,
  });

  final SavedItem item;
  final VoidCallback? onTap;

  /// INVENTED (C3): opens the shared item action menu from the result row.
  final void Function(BuildContext anchor)? onMorePressed;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final String badgeLabel = TypeBadge.shortLabelFor(item.type).toUpperCase();

    return Semantics(
      button: true,
      label: item.title,
      child: Material(
        color: c.surface,
        borderRadius: AppRadii.cardRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.cardRadius,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x14),
            decoration: appCardDecoration(context),
            child: Row(
              children: <Widget>[
                Container(
                  width: AppSpacing.resultTileSize,
                  height: AppSpacing.resultTileSize,
                  decoration: BoxDecoration(
                    color: c.surfaceAlt,
                    borderRadius: AppRadii.chipRadius,
                  ),
                  child: Icon(
                    AppIcons.forItemType(item.type),
                    size: 22,
                    color: c.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.resultTitle.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.x6,
                              vertical: AppSpacing.x2,
                            ),
                            decoration: BoxDecoration(
                              color: c.primaryContainer,
                              borderRadius: AppRadii.tinyRadius,
                            ),
                            child: Text(
                              badgeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.overlineBadge.copyWith(
                                color: c.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              item.source ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySm.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (onMorePressed != null)
                  Builder(
                    builder: (BuildContext anchor) => IconButton(
                      onPressed: () => onMorePressed!(anchor),
                      tooltip: SharedStrings.itemActionsTooltip,
                      iconSize: 20,
                      icon: Icon(AppIcons.moreVert, color: c.textSecondary),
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
