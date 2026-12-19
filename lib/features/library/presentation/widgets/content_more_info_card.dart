import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/type_badge.dart';
import '../../../../data/models/saved_item.dart';
import '../../../../core/utils/time_label.dart';

/// S05 "More Information" expandable card.
///
/// The expand/collapse toggle is pure visual state (local [State]); the rows
/// show stored details only.
class ContentMoreInfoCard extends StatefulWidget {
  const ContentMoreInfoCard({required this.item, super.key});

  final SavedItem item;

  @override
  State<ContentMoreInfoCard> createState() => _ContentMoreInfoCardState();
}

class _ContentMoreInfoCardState extends State<ContentMoreInfoCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final SavedItem item = widget.item;

    return Container(
      decoration: appCardDecoration(context, radius: AppRadii.largeCardRadius),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Semantics(
            button: true,
            expanded: _expanded,
            label: ContentDetailsStrings.contentDetailsMoreInfo,
            child: InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    Icon(AppIcons.info, size: 18, color: c.primary),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        ContentDetailsStrings.contentDetailsMoreInfo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelSm.copyWith(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        AppIcons.expandMore,
                        size: 18,
                        color: c.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Divider(
                    height: AppSpacing.hairline,
                    thickness: AppSpacing.dividerThickness,
                    color: c.divider,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _InfoRow(
                    label: ContentDetailsStrings.contentDetailsOriginalUrl,
                    value:
                        item.url ?? ContentDetailsStrings.contentDetailsNoUrl,
                  ),
                  _InfoRow(
                    label: ContentDetailsStrings.contentDetailsContentType,
                    value:
                        '${TypeBadge.labelFor(item.type)} '
                        '${ContentDetailsStrings.contentDetailsAutoDetectedSuffix}',
                  ),
                  _InfoRow(
                    label: ContentDetailsStrings.contentDetailsDateAdded,
                    value: formatDateTimeLabel(item.createdAt),
                  ),
                  _InfoRow(
                    label: ContentDetailsStrings.contentDetailsLastUpdated,
                    value: formatTimeLabel(item.updatedAt),
                  ),
                  _InfoRow(
                    label: ContentDetailsStrings.contentDetailsSource,
                    value:
                        item.source ??
                        CollectionDetailsStrings.contentDetailsValueDash,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: context.text.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: context.text.bodySm.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
