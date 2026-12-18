import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/view_mode_toggle.dart';

/// S04 list toolbar: "Collection Items" + derived count pill, "Recently Saved"
/// sort control and the Grid/List view toggle.
class CollectionItemsToolbar extends StatelessWidget {
  const CollectionItemsToolbar({
    required this.itemCount,
    required this.isGrid,
    required this.onViewModeChanged,
    this.onSortTap,
    super.key,
  });

  final int itemCount;
  final bool isGrid;
  final ValueChanged<bool> onViewModeChanged;
  final VoidCallback? onSortTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Row(
      children: <Widget>[
        Expanded(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(
                child: Text(
                  AppStrings.collectionDetailsItemsHeading,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelLg.copyWith(color: c.textPrimary),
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
                    color: c.surfaceAlt,
                    borderRadius: AppRadii.pillRadius,
                  ),
                  child: Text(
                    '$itemCount ${AppStrings.savedItemsSuffix}',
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
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2),
              minimumSize: const Size(0, AppSpacing.minTapTarget),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: Text(
                    AppStrings.savedSortLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.textButton.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                Icon(AppIcons.expandMore, size: 16, color: c.textSecondary),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.x2),
        ViewModeToggle(isGrid: isGrid, onChanged: onViewModeChanged),
      ],
    );
  }
}
