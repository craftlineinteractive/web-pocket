import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/saved_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'type_badge.dart';
import 'type_thumbnail.dart';
import '../utils/time_label.dart';

/// One saved item in a list (MOCKUP.md 4.6).
///
/// Supports both the S01/S02 layout (56px thumbnail with corner badge, title
/// above type badge + saved time) and the S04 layout (48px tile without corner
/// badge, type badge above title + "Source • Time" line, optional highlight).
class SavedContentTile extends StatelessWidget {
  const SavedContentTile({
    required this.item,
    this.onTap,
    this.onMoreTap,
    this.onMorePressed,
    this.subtitle,
    this.thumbnailSize = AppSpacing.thumbnailSize,
    this.thumbnailRadius = AppRadii.sm,
    this.showThumbnailBadge = true,
    this.badgeAboveTitle = false,
    this.highlighted = false,
    super.key,
  });

  final SavedItem item;
  final VoidCallback? onTap;
  final VoidCallback? onMoreTap;

  /// Optional callback providing the overflow button's [BuildContext] for
  /// anchoring [ItemActionMenu].
  final void Function(BuildContext anchorContext)? onMorePressed;

  /// Optional custom metadata line (e.g. "Source • Yesterday" in S04).
  final String? subtitle;
  final double thumbnailSize;
  final double thumbnailRadius;
  final bool showThumbnailBadge;
  final bool badgeAboveTitle;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final String metaText =
        subtitle ??
        '${SharedStrings.savedPrefix} ${formatTimeLabel(item.createdAt)}';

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
            decoration: appCardDecoration(context).copyWith(
              border: highlighted
                  ? Border.all(
                      color: c.primary,
                      width: AppSpacing.focusBorderWidth,
                    )
                  : null,
            ),
            child: Row(
              children: <Widget>[
                TypeThumbnail(
                  type: item.type,
                  size: thumbnailSize,
                  radius: thumbnailRadius,
                  badgeIcon: showThumbnailBadge
                      ? TypeThumbnail.iconFor(item.type)
                      : null,
                ),
                const SizedBox(width: AppSpacing.x14),
                Expanded(
                  child: badgeAboveTitle
                      ? _S04TextColumn(item: item, metaText: metaText)
                      : _DefaultTextColumn(item: item, metaText: metaText),
                ),
                const SizedBox(width: AppSpacing.xxs),
                Builder(
                  builder: (BuildContext buttonContext) {
                    return IconButton(
                      onPressed: () {
                        onMorePressed?.call(buttonContext);
                        onMoreTap?.call();
                      },
                      tooltip: SharedStrings.itemActionsTooltip,
                      iconSize: 18,
                      style: highlighted
                          ? IconButton.styleFrom(backgroundColor: c.surfaceAlt)
                          : null,
                      icon: Icon(
                        AppIcons.moreVert,
                        color: highlighted ? c.textPrimary : c.textSecondary,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DefaultTextColumn extends StatelessWidget {
  const _DefaultTextColumn({required this.item, required this.metaText});

  final SavedItem item;
  final String metaText;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.itemTitle.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          children: <Widget>[
            Flexible(child: TypeBadge(type: item.type)),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                metaText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.meta.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _S04TextColumn extends StatelessWidget {
  const _S04TextColumn({required this.item, required this.metaText});

  final SavedItem item;
  final String metaText;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TypeBadge(type: item.type, tinted: false),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.itemTitle.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: AppSpacing.x2),
        Text(
          metaText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.meta.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}
