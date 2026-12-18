import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// `All Saved  [N items]` on the left, sort control and view-mode toggle on the
/// right (S02, MOCKUP.md section 6).
///
/// The item count is always passed in, derived from the data source. The left
/// group takes the remaining width so the title only ellipsizes when the row is
/// genuinely too narrow (360dp at text scale 1.3).
class SavedListToolbar extends StatelessWidget {
  const SavedListToolbar({
    required this.itemCount,
    this.onSortTap,
    this.onViewModeTap,
    super.key,
  });

  final int itemCount;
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
                  AppStrings.savedAllSaved,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      context.text.sectionTitle.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              DecoratedBox(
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
                    '$itemCount ${AppStrings.savedItemsSuffix}',
                    maxLines: 1,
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
        TextButton(
          onPressed: onSortTap,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            minimumSize: const Size(0, AppSpacing.minTapTarget),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                AppStrings.savedSortLabel,
                maxLines: 1,
                style: context.text.textButton.copyWith(
                  color: c.textSecondary,
                ),
              ),
              Icon(AppIcons.expandMore, size: 16, color: c.textSecondary),
            ],
          ),
        ),
        IconButton(
          onPressed: onViewModeTap,
          tooltip: AppStrings.collectionsListViewTooltip,
          iconSize: 20,
          icon: Icon(AppIcons.viewList, color: c.primary),
        ),
      ],
    );
  }
}
