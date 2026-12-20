import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

/// Compact Grid/List view toggle shared by S03 Collections and S04 Collection
/// Details. Visual-only; the mockup's compact 40x32 visual sits inside a
/// 48px-high hit area (B4 single-line toolbar fix).
class ViewModeToggle extends StatelessWidget {
  const ViewModeToggle({
    required this.isGrid,
    required this.onChanged,
    super.key,
  });

  final bool isGrid;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.x2),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _ModeButton(
            icon: AppIcons.gridView,
            tooltip: CollectionsStrings.collectionsGridViewTooltip,
            selected: isGrid,
            expandLeft: true,
            onTap: () => onChanged(true),
          ),
          _ModeButton(
            icon: AppIcons.viewList,
            tooltip: CollectionsStrings.collectionsListViewTooltip,
            selected: !isGrid,
            expandLeft: false,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.expandLeft,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final bool expandLeft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: AppSpacing.minTapTarget - AppSpacing.xs,
        height: AppSpacing.chipHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned.fill(
              child: AnimatedContainer(
                duration: AppMotion.fast,
                curve: AppMotion.easeOut,
                decoration: BoxDecoration(
                  color: selected ? c.primaryContainer : AppColors.transparent,
                  borderRadius: AppRadii.pillRadius,
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 18,
                  color: selected ? c.primary : c.textTertiary,
                ),
              ),
            ),
            Positioned(
              left: expandLeft ? -AppSpacing.xs : 0,
              right: expandLeft ? 0 : -AppSpacing.xs,
              top: -AppSpacing.xs,
              bottom: -AppSpacing.xs,
              child: Semantics(
                button: true,
                selected: selected,
                label: tooltip,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
