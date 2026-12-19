import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Full-width primary button (MOCKUP.md 4.10).
///
/// B4 shape: fully rounded pill, 52px tall (44 compact), primary fill, 20px
/// leading icon, and a subtle press scale (no ripple outside the pill).
class PrimaryButton extends StatefulWidget {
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
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final bool enabled = widget.onPressed != null;

    void setPressed(bool pressed) {
      if (pressed != _pressed) setState(() => _pressed = pressed);
    }

    final Widget button = Listener(
      onPointerDown: (_) => setPressed(true),
      onPointerUp: (_) => setPressed(false),
      onPointerCancel: (_) => setPressed(false),
      child: FilledButton(
        onPressed: widget.onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          minimumSize: Size(
            widget.expand ? double.infinity : AppSpacing.minTapTarget,
            widget.height,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          textStyle: context.text.button,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(widget.icon, size: widget.iconSize, color: c.onPrimary),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.button.copyWith(color: c.onPrimary),
              ),
            ),
          ],
        ),
      ),
    );

    return AnimatedScale(
      scale: _pressed && enabled ? AppMotion.pressedScale : 1.0,
      duration: AppMotion.fast,
      curve: AppMotion.easeOut,
      child: SizedBox(
        height: widget.height,
        width: widget.expand ? double.infinity : null,
        child: button,
      ),
    );
  }
}
