import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../data/models/saved_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'type_badge.dart';
import 'type_thumbnail.dart';

/// One saved item in a list (MOCKUP.md 4.6).
///
/// 12px radius card on surface with a 1px border, 12px padding, a 56px
/// thumbnail with a corner type badge, a single-line title, a type badge and
/// the relative saved time, plus an overflow button.
class SavedContentTile extends StatelessWidget {
  const SavedContentTile({
    required this.item,
    this.onTap,
    this.onMoreTap,
    super.key,
  });

  final SavedItem item;
  final VoidCallback? onTap;
  final VoidCallback? onMoreTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Semantics(
      button: true,
      label: '${item.title}, ${TypeBadge.labelFor(item.type)}',
      child: Material(
        color: c.surface,
        borderRadius: AppRadii.cardRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.cardRadius,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: AppRadii.cardRadius,
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: <Widget>[
                TypeThumbnail(
                  type: item.type,
                  badgeIcon: TypeThumbnail.iconFor(item.type),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.itemTitle.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Flexible(child: TypeBadge(type: item.type)),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '${AppStrings.savedPrefix} ${item.savedAtLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.meta.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onMoreTap,
                  tooltip: AppStrings.itemActionsTooltip,
                  iconSize: 18,
                  icon: Icon(Icons.more_vert, color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
