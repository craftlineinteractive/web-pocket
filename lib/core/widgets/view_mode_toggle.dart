import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

/// Compact Grid/List view toggle shared by S03 Collections and S04 Collection
/// Details. Visual-only; enforces a 48px-height touch target via padding/size.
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
            tooltip: AppStrings.collectionsGridViewTooltip,
            selected: isGrid,
            onTap: () => onChanged(true),
          ),
          _ModeButton(
            icon: AppIcons.viewList,
            tooltip: AppStrings.collectionsListViewTooltip,
            selected: !isGrid,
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
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      iconSize: 18,
      constraints: const BoxConstraints(
        minWidth: AppSpacing.minTapTarget,
        minHeight: AppSpacing.minTapTarget,
      ),
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor:
            selected ? c.primaryContainer : AppColors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.pillRadius,
        ),
        animationDuration: AppMotion.fast,
      ),
      icon: Icon(
        icon,
        color: selected ? c.primary : c.textTertiary,
      ),
    );
  }
}
