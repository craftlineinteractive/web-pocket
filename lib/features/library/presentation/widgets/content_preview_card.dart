import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/type_badge.dart';
import '../../../../core/widgets/type_thumbnail.dart';
import '../../../../data/models/saved_item.dart';
import '../../../../core/utils/time_label.dart';

/// S05 preview card: offline 16:9 type placeholder with overlaid type badge,
/// source + saved time, title, URL chip and description.
class ContentPreviewCard extends StatelessWidget {
  const ContentPreviewCard({required this.item, super.key});

  final SavedItem item;

  String _displayUrl(String url) {
    String out = url;
    if (out.startsWith(CollectionDetailsStrings.contentDetailsUrlScheme)) {
      out = out.substring(
        CollectionDetailsStrings.contentDetailsUrlScheme.length,
      );
    }
    if (out.endsWith('/')) {
      out = out.substring(0, out.length - 1);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final bool neutral = TypeThumbnail.usesNeutralTint(item.type);
    final String typeLabel = TypeBadge.labelFor(item.type).toUpperCase();

    return Container(
      decoration: appCardDecoration(context, radius: AppRadii.largeCardRadius),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: ColoredBox(
                    color: neutral
                        ? c.thumbnailNeutralBg
                        : c.thumbnailPrimaryBg,
                    child: Center(
                      child: Icon(
                        AppIcons.forItemType(item.type),
                        size: 56,
                        color: neutral
                            ? c.thumbnailNeutralFg
                            : c.thumbnailPrimaryFg,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x10,
                      vertical: AppSpacing.x2,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface.withValues(alpha: 0.92),
                      borderRadius: AppRadii.pillRadius,
                      border: appBorder(c.border.withValues(alpha: 0.8)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          AppIcons.forItemType(item.type),
                          size: 14,
                          color: c.primary,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(
                          typeLabel,
                          maxLines: 1,
                          style: context.text.overlineBadge.copyWith(
                            color: c.textPrimary,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        item.source ??
                            CollectionDetailsStrings.contentDetailsValueDash,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.meta.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      width: AppSpacing.dotSize,
                      height: AppSpacing.dotSize,
                      decoration: BoxDecoration(
                        color: c.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      '${CollectionDetailsStrings.contentDetailsSavedPrefix} '
                      '${formatTimeLabel(item.createdAt)}',
                      maxLines: 1,
                      style: context.text.meta.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.detailHeadline.copyWith(
                    color: c.textPrimary,
                    height: 1.3,
                  ),
                ),
                if (item.url != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x10,
                      vertical: AppSpacing.x6,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceAlt,
                      borderRadius: AppRadii.chipRadius,
                      border: appBorder(c.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(AppIcons.link, size: 15, color: c.primary),
                        const SizedBox(width: AppSpacing.x6),
                        Flexible(
                          child: Text(
                            _displayUrl(item.url!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.chip.copyWith(color: c.primary),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x6),
                        Icon(
                          AppIcons.openInNew,
                          size: 13,
                          color: c.textTertiary,
                        ),
                      ],
                    ),
                  ),
                ],
                if (item.description != null &&
                    item.description!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    item.description!,
                    style: context.text.bodySm.copyWith(
                      color: c.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
