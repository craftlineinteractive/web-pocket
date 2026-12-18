import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Visual-only search entry point (MOCKUP.md 4.4).
///
/// 46px high, 12px radius, surface background, 1px border, leading search icon
/// and a trailing filter icon. Not a text field: tapping it is meant to open the
/// search screen, which is why the whole surface is one tap target.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    required this.hint,
    this.onTap,
    this.onFilterTap,
    this.showFilter = true,
    this.trailing,
    this.radius = AppRadii.md,
    super.key,
  });

  final String hint;
  final VoidCallback? onTap;
  final VoidCallback? onFilterTap;
  final bool showFilter;

  /// Optional widget replacing the filter button (used by S07 later).
  final Widget? trailing;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final BorderRadius borderRadius = AppRadii.all(radius);

    return Semantics(
      button: true,
      label: hint,
      child: Material(
        color: c.surface,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Container(
            height: AppSpacing.searchFieldHeight,
            padding: const EdgeInsets.only(
              left: AppSpacing.x14,
              right: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: <Widget>[
                Icon(AppIcons.search, size: 20, color: c.textSecondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.searchHint.copyWith(
                      color: c.textTertiary,
                    ),
                  ),
                ),
                ?trailing,
                if (trailing == null && showFilter)
                  IconButton(
                    onPressed: onFilterTap,
                    tooltip: AppStrings.filterTooltip,
                    iconSize: 20,
                    icon: Icon(AppIcons.tune, color: c.textSecondary),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
