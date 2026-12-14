import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Full-width primary button (MOCKUP.md 4.10).
///
/// 48px tall, 12px radius, primary fill and a 20px leading icon.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.icon,
    this.onPressed,
    this.height = AppSpacing.primaryButtonHeight,
    this.expand = true,
    this.iconSize = 20,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final double height;
  final bool expand;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    final Widget button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        minimumSize: Size(expand ? double.infinity : AppSpacing.minTapTarget, height),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        textStyle: context.text.button,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
        ),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: iconSize, color: c.onPrimary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.button.copyWith(color: c.onPrimary),
            ),
          ),
        ],
      ),
    );

    return SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: button,
    );
  }
}
