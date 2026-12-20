import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// One bottom navigation destination.
@immutable
class NavDestination {
  const NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// The four destinations in mockup order (MOCKUP.md 4.1).
const List<NavDestination> kNavDestinations = <NavDestination>[
  NavDestination(
    label: SharedStrings.navHome,
    icon: AppIcons.home,
    selectedIcon: AppIcons.homeFilled,
  ),
  NavDestination(
    label: SharedStrings.navSaved,
    icon: AppIcons.bookmarkBorder,
    selectedIcon: AppIcons.bookmark,
  ),
  NavDestination(
    label: SharedStrings.navCollections,
    icon: AppIcons.folder,
    selectedIcon: AppIcons.folderFilled,
  ),
  NavDestination(
    label: SharedStrings.navSettings,
    icon: AppIcons.settingsOutlined,
    selectedIcon: AppIcons.settings,
  ),
];

/// Fixed 4-destination bottom bar (MOCKUP.md 4.1).
///
/// 68px tall on the surface color with a 1px top divider. B4 shape: a rounded
/// primaryContainer indicator pill sits behind the selected icon (token
/// driven: navIndicatorWidth/Height), with a filled icon and a primary 600
/// label. Rebuilt (not Material NavigationBar) to keep the mockup label size
/// and 68px height.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSpacing.bottomNavHeight,
          child: Row(
            children: <Widget>[
              for (int i = 0; i < kNavDestinations.length; i++)
                Expanded(
                  child: _NavItem(
                    destination: kNavDestinations[i],
                    selected: i == selectedIndex,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color color = selected ? c.primary : c.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkResponse(
        onTap: onTap,
        radius: AppSpacing.navInkRadius,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.easeOut,
              width: AppSpacing.navIndicatorWidth,
              height: AppSpacing.navIndicatorHeight,
              decoration: BoxDecoration(
                color: selected ? c.primaryContainer : AppColors.transparent,
                borderRadius: AppRadii.pillRadius,
              ),
              alignment: Alignment.center,
              child: Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: AppSpacing.iconDefault,
                color: color,
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.navLabel.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
