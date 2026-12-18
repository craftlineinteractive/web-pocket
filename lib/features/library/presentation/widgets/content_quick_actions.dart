import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S05 quick-actions hint row: tune icon + note text + destructive Delete.
class ContentQuickActions extends StatelessWidget {
  const ContentQuickActions({this.onDeleteTap, super.key});

  final VoidCallback? onDeleteTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: c.surfaceAlt.withValues(alpha: 0.6),
        borderRadius: AppRadii.cardRadius,
        border: appBorder(c.border.withValues(alpha: 0.8)),
      ),
      child: Row(
        children: <Widget>[
          Icon(AppIcons.tune, size: 16, color: c.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              AppStrings.contentDetailsQuickActionsNote,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.meta.copyWith(color: c.textSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          TextButton(
            onPressed: onDeleteTap,
            style: TextButton.styleFrom(
              foregroundColor: c.error,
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
                Icon(AppIcons.deleteOutline, size: 14, color: c.error),
                const SizedBox(width: 4),
                Text(
                  AppStrings.contentDetailsDelete,
                  style: context.text.meta.copyWith(
                    color: c.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
