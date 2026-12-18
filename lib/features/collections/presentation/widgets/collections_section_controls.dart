import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/view_mode_toggle.dart';

/// Section header, sort dropdown, view-mode toggle, and full-width Create
/// Collection button for S03 (merged Light controls + Dark count pill).
class CollectionsSectionControls extends StatelessWidget {
  const CollectionsSectionControls({
    required this.collectionCount,
    required this.isGrid,
    required this.onViewModeChanged,
    required this.onCreateTap,
    this.onSortTap,
    super.key,
  });

  final int collectionCount;
  final bool isGrid;
  final ValueChanged<bool> onViewModeChanged;
  final VoidCallback onCreateTap;
  final VoidCallback? onSortTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      AppStrings.collectionsMyCollections,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.sectionTitle.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.countPillMaxWidth,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x6,
                        vertical: AppSpacing.x2,
                      ),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: AppRadii.pillRadius,
                        border: appBorder(c.border),
                      ),
                      child: Text(
                        '$collectionCount',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.meta.copyWith(
                          color: c.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.sortControlMaxWidth,
              ),
              child: TextButton(
                onPressed: onSortTap,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x2,
                  ),
                  minimumSize: const Size(0, AppSpacing.minTapTarget),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        AppStrings.collectionsSortLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.textButton.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x2),
                    Icon(
                      AppIcons.keyboardArrowDown,
                      size: 18,
                      color: c.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.x2),
            ViewModeToggle(isGrid: isGrid, onChanged: onViewModeChanged),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        PrimaryButton(
          label: AppStrings.collectionsCreateButton,
          icon: AppIcons.add,
          height: AppSpacing.compactButtonHeight,
          onPressed: onCreateTap,
        ),
      ],
    );
  }
}
