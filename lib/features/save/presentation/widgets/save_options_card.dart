import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/tag_chip.dart';
import '../../../../data/models/tag.dart';

/// S06 "Additional Options" card: "Add to Favorites" switch and tag chips.
///
/// Both are visual state only: the switch toggles in place, removing a tag
/// updates the local chip list, and "Add Tag" is a `TODO(logic)` stub.
class SaveOptionsCard extends StatelessWidget {
  const SaveOptionsCard({
    required this.favorite,
    required this.onFavoriteChanged,
    required this.tags,
    required this.onRemoveTag,
    required this.onAddTagTap,
    super.key,
  });

  final bool favorite;
  final ValueChanged<bool> onFavoriteChanged;
  final List<Tag> tags;
  final ValueChanged<Tag> onRemoveTag;
  final VoidCallback onAddTagTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.x14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadii.cardRadius,
        border: appBorder(c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(AppIcons.star, size: 20, color: c.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppStrings.saveAddToFavorites,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelMediumStrong
                      .copyWith(color: c.textPrimary),
                ),
              ),
              AppSwitch(
                value: favorite,
                semanticsLabel: AppStrings.saveFavoriteTooltip,
                onChanged: onFavoriteChanged,
              ),
            ],
          ),
          Divider(height: AppSpacing.md, thickness: 1, color: c.divider),
          Row(
            children: <Widget>[
              Icon(AppIcons.label, size: 17, color: c.textTertiary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                AppStrings.saveTagsLabel,
                style: context.text.bodySm.copyWith(
                  color: c.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              for (final Tag tag in tags)
                TagChip(
                  label: tag.name,
                  onRemove: () => onRemoveTag(tag),
                ),
              _AddTagChip(onTap: onAddTagTap),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddTagChip extends StatelessWidget {
  const _AddTagChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Semantics(
      button: true,
      label: AppStrings.saveAddTag,
      child: Material(
        color: c.primaryContainer,
        borderRadius: AppRadii.chipRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.chipRadius,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x10,
              vertical: AppSpacing.x5,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadii.chipRadius,
              border: appBorder(c.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(AppIcons.add, size: 14, color: c.primary),
                const SizedBox(width: 4),
                Text(
                  AppStrings.saveAddTag,
                  maxLines: 1,
                  style: context.text.chip.copyWith(color: c.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
