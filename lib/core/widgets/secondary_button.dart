import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Outlined secondary button (MOCKUP.md 4.11) used for actions like "Share".
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    this.icon,
    this.onPressed,
    this.height = AppSpacing.compactButtonHeight,
    super.key,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: c.surfaceAlt,
          foregroundColor: c.textPrimary,
          side: const BorderSide(color: AppColors.transparent),
          minimumSize: Size(AppSpacing.minTapTarget, height),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: const StadiumBorder(),
          textStyle: context.text.button,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 18, color: c.textSecondary),
              const SizedBox(width: AppSpacing.x6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.button.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Square 48x48-minimum-target outlined icon button (MOCKUP.md 4.11),
/// used for the S05 Favorite and More action buttons.
class IconActionButton extends StatelessWidget {
  const IconActionButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.active = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: active,
        label: tooltip,
        child: Material(
          color: active ? c.primaryContainer : c.surface,
          borderRadius: AppRadii.pillRadius,
          child: InkWell(
            onTap: onPressed,
            borderRadius: AppRadii.pillRadius,
            child: Container(
              width: AppSpacing.minTapTarget,
              height: AppSpacing.minTapTarget,
              decoration: BoxDecoration(
                borderRadius: AppRadii.pillRadius,
                boxShadow: Theme.of(context).brightness == Brightness.dark
                    ? AppElevation.floatingDark
                    : AppElevation.floating,
              ),
              child: Icon(
                icon,
                size: 20,
                color: active ? c.primary : c.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
