import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'primary_button.dart';

/// Designed empty-state block (MOCKUP.md 4.17), used when a collection has 0
/// saved items on S04.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon = AppIcons.add,
    this.onActionTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: appCardDecoration(context, radius: AppRadii.largeCardRadius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: AppSpacing.emptyStateIconSize,
            height: AppSpacing.emptyStateIconSize,
            decoration: BoxDecoration(
              color: c.surfaceAlt,
              shape: BoxShape.circle,
              border: appBorder(c.border),
            ),
            child: Icon(icon, size: 30, color: c.textTertiary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.text.sectionTitle.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xxs),
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.emptyStateMaxWidth,
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: context.text.bodySm.copyWith(color: c.textSecondary),
            ),
          ),
          if (actionLabel != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: actionLabel!,
              icon: actionIcon,
              height: AppSpacing.compactButtonHeight,
              expand: false,
              iconSize: 18,
              onPressed: onActionTap,
            ),
          ],
        ],
      ),
    );
  }
}
