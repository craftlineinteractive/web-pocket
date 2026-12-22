import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/plural.dart';

/// `All Saved  [N items]` on the left, sort control and view icon on the
/// right (S02, MOCKUP.md section 6). Single line at every supported width.
///
/// The left group takes the remaining width so the title only ellipsizes when
/// the row is genuinely too narrow (360dp at text scale 1.3). The count pill
/// and the sort control are capped at `countPillMaxWidth` /
/// `sortControlMaxWidth` so they never squeeze the title out.
class SavedListToolbar extends StatelessWidget {
  const SavedListToolbar({
    required this.itemCount,
    this.sortLabel = SavedStrings.savedSortLabel,
    this.onSortTap,
    this.onViewModeTap,
    super.key,
  });

  final int itemCount;
  final String sortLabel;
  final VoidCallback? onSortTap;
  final VoidCallback? onViewModeTap;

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
                  SavedStrings.savedAllSaved,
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
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surfaceAlt,
                    borderRadius: AppRadii.pillRadius,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.x2,
                    ),
                    child: Text(
                      pluralCount(
                        itemCount,
                        SavedStrings.savedItemSingular,
                        SavedStrings.savedItemsSuffix,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.meta.copyWith(
                        color: c.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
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
                    sortLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.textButton.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                Icon(AppIcons.expandMore, size: 18, color: c.textSecondary),
              ],
            ),
          ),
        ),
        IconButton(
          onPressed: onViewModeTap,
          tooltip: CollectionsStrings.collectionsListViewTooltip,
          iconSize: 20,
          icon: Icon(AppIcons.viewList, color: c.primary),
        ),
      ],
    );
  }
}
