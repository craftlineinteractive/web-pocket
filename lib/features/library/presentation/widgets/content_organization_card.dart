import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/collection_picker_row.dart';
import '../../../../core/widgets/tag_chip.dart';
import '../../../../data/models/saved_item.dart';
import '../../../../data/models/tag.dart';
import '../../../../core/utils/time_label.dart';

/// S05 "Organization" card: collection picker, tag chips + Edit, saved date.
class ContentOrganizationCard extends StatelessWidget {
  const ContentOrganizationCard({
    required this.item,
    required this.tags,
    this.collectionName,
    this.onCollectionTap,
    this.onEditTagsTap,
    super.key,
  });

  final SavedItem item;
  final List<Tag> tags;
  final String? collectionName;
  final VoidCallback? onCollectionTap;
  final VoidCallback? onEditTagsTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: appCardDecoration(context, radius: AppRadii.largeCardRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  ContentDetailsStrings.contentDetailsOrgHeader,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.uppercaseLabel.copyWith(
                    color: c.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  ContentDetailsStrings.contentDetailsOrgSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: context.text.meta.copyWith(color: c.textTertiary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Divider(
            height: AppSpacing.hairline,
            thickness: AppSpacing.dividerThickness,
            color: c.divider,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Icon(AppIcons.folder, size: 18, color: c.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  ContentDetailsStrings.contentDetailsCollectionLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySm.copyWith(color: c.textSecondary),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: CollectionPickerRow(
                  label:
                      collectionName ??
                      ContentDetailsStrings.contentDetailsUnfiled,
                  onTap: onCollectionTap,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Icon(AppIcons.label, size: 18, color: c.secondary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  ContentDetailsStrings.contentDetailsTagsLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySm.copyWith(color: c.textSecondary),
                ),
              ),
              TextButton(
                onPressed: onEditTagsTap,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxs,
                  ),
                  minimumSize: const Size(
                    AppSpacing.minTapTarget,
                    AppSpacing.minTapTarget,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(AppIcons.add, size: 14, color: c.primary),
                    const SizedBox(width: AppSpacing.x2),
                    Text(
                      ContentDetailsStrings.contentDetailsEditAction,
                      style: context.text.meta.copyWith(
                        color: c.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.x26),
            child: tags.isEmpty
                ? Text(
                    ContentDetailsStrings.contentDetailsNoTags,
                    style: context.text.meta.copyWith(color: c.textTertiary),
                  )
                : Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      for (final Tag tag in tags) TagChip(label: tag.name),
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Divider(
            height: AppSpacing.hairline,
            thickness: AppSpacing.dividerThickness,
            color: c.divider,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Icon(AppIcons.calendarToday, size: 18, color: c.textTertiary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  ContentDetailsStrings.contentDetailsSavedDateLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySm.copyWith(color: c.textSecondary),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  formatDateLabel(item.createdAt),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: context.text.labelSm.copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
