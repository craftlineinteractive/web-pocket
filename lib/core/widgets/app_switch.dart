import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

/// Visual-only toggle switch (MOCKUP.md 4.14), used by S06 and S09.
///
/// Material 3 shape: 48x28 track, 22px thumb. The tap target is padded to the
/// 48x48 minimum without changing the visual size. The switch never changes
/// app settings by itself; callers own the visual state.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    required this.value,
    this.onChanged,
    this.semanticsLabel,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color track = value ? c.primary : c.border;
    final Color thumb = value ? c.onPrimary : c.surface;

    return Semantics(
      toggled: value,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: SizedBox(
          width: AppSpacing.minTapTarget,
          height: AppSpacing.minTapTarget,
          child: Center(
            child: Container(
              width: AppSpacing.switchWidth,
              height: AppSpacing.switchHeight,
              padding: const EdgeInsets.all(AppSpacing.x3),
              decoration: BoxDecoration(
                color: track,
                borderRadius: AppRadii.pillRadius,
              ),
              child: AnimatedAlign(
                duration: AppMotion.fast,
                curve: AppMotion.easeOut,
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: AppSpacing.switchThumbSize,
                  height: AppSpacing.switchThumbSize,
                  decoration: BoxDecoration(
                    color: thumb,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
