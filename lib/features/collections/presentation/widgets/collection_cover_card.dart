import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/plural.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../data/models/collection.dart';

/// S04 cover card: collection icon tile, name, derived count + "Updated
/// recently" line, overflow button, description, divider, "Add Content" and
/// "Share" actions (Light structure, MOCKUP.md section 6, S04).
class CollectionCoverCard extends StatelessWidget {
  const CollectionCoverCard({
    required this.collection,
    required this.itemCount,
    this.onMoreTap,
    this.onAddContentTap,
    this.onShareTap,
    super.key,
  });

  final Collection collection;
  final int itemCount;
  final VoidCallback? onMoreTap;
  final VoidCallback? onAddContentTap;
  final VoidCallback? onShareTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final String countLabel = pluralCount(
      itemCount,
      CollectionDetailsStrings.collectionDetailsSavedItemSingular,
      CollectionDetailsStrings.collectionDetailsSavedItemsSuffix,
    );
    final String meta =
        '$countLabel${CollectionDetailsStrings.metaSeparator}'
        '${CollectionDetailsStrings.collectionDetailsUpdatedRecently}';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: appCardDecoration(context, radius: AppRadii.largeCardRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: AppSpacing.iconWellSize,
                height: AppSpacing.iconWellSize,
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: AppRadii.cardRadius,
                ),
                child: Icon(
                  AppIcons.forCollection(collection.iconKey),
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
                      collection.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.headlineSm.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySm.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onMoreTap,
                tooltip:
                    CollectionDetailsStrings.collectionDetailsOptionsTooltip,
                iconSize: 20,
                icon: Icon(AppIcons.moreVert, color: c.textSecondary),
              ),
            ],
          ),
          if (collection.description != null &&
              collection.description!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              collection.description!,
              style: context.text.bodyMd.copyWith(color: c.textSecondary),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Divider(
            height: AppSpacing.hairline,
            thickness: AppSpacing.dividerThickness,
            color: c.divider,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: PrimaryButton(
                  label: CollectionDetailsStrings.collectionDetailsAddContent,
                  icon: AppIcons.add,
                  height: AppSpacing.compactButtonHeight,
                  iconSize: 16,
                  onPressed: onAddContentTap,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              SecondaryButton(
                label: CollectionDetailsStrings.collectionDetailsShare,
                icon: AppIcons.share,
                height: AppSpacing.compactButtonHeight,
                onPressed: onShareTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
