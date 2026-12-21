import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/toolbar_sort_button.dart';
import '../../../../core/widgets/view_mode_toggle.dart';

/// Section header, sort dropdown, view-mode toggle, and full-width Create
/// Collection button for S03 (merged Light controls + Dark count pill).
///
/// Toolbar rules:
/// - Screen narrower than `AppSpacing.compactToolbarWidth` (380dp): the sort
///   control is icon-only so "My Collections" never truncates at 360dp.
/// - Text scale above 1.15: the toolbar wraps onto a second line instead of
///   overflowing.
class CollectionsSectionControls extends StatelessWidget {
  const CollectionsSectionControls({
    required this.collectionCount,
    required this.isGrid,
    required this.onViewModeChanged,
    required this.onCreateTap,
    this.sortLabel = CollectionsStrings.collectionsSortLabel,
    this.onSortTap,
    super.key,
  });

  final int collectionCount;
  final bool isGrid;
  final String sortLabel;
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
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool compactSort =
                MediaQuery.sizeOf(context).width <
                AppSpacing.compactToolbarWidth;
            final bool wrap =
                MediaQuery.textScalerOf(context).scale(1.0) > 1.15;

            final Widget titleGroup = Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: Text(
                    CollectionsStrings.collectionsMyCollections,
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
            );
            final Widget sortButton = ToolbarSortButton(
              label: sortLabel,
              compact: compactSort,
              onTap: onSortTap,
            );
            final Widget toggle = ViewModeToggle(
              isGrid: isGrid,
              onChanged: onViewModeChanged,
            );

            if (wrap) {
              return Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.x2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                    child: titleGroup,
                  ),
                  sortButton,
                  toggle,
                ],
              );
            }
            return Row(
              children: <Widget>[
                Expanded(child: titleGroup),
                sortButton,
                const SizedBox(width: AppSpacing.x2),
                toggle,
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        PrimaryButton(
          label: CollectionsStrings.collectionsCreateButton,
          icon: AppIcons.add,
          height: AppSpacing.compactButtonHeight,
          onPressed: onCreateTap,
        ),
      ],
    );
  }
}
