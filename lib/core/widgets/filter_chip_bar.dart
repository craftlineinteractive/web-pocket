import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/item_type.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// A filter option in the chip bar. `null` [type] means "All".
@immutable
class FilterOption {
  const FilterOption({required this.label, required this.icon, this.type});

  final String label;
  final IconData icon;
  final ItemType? type;
}

/// The canonical chip order used by S01, S02, S04 and S07.
///
/// MOCKUP.md notes S01 omits the "Articles" chip while S02/S04/S07 include it;
/// the complete list is used everywhere (see the conflict table in
/// docs/BUILD_LOG.md).
const List<FilterOption> kFilterOptions = <FilterOption>[
  FilterOption(label: AppStrings.filterAll, icon: AppIcons.gridView),
  FilterOption(
      label: AppStrings.filterLinks, icon: AppIcons.link, type: ItemType.website),
  FilterOption(
      label: AppStrings.filterSocial,
      icon: AppIcons.chatBubbleOutline,
      type: ItemType.social),
  FilterOption(
      label: AppStrings.filterVideos,
      icon: AppIcons.playCircleOutline,
      type: ItemType.video),
  FilterOption(
      label: AppStrings.filterImages, icon: AppIcons.image, type: ItemType.image),
  FilterOption(
      label: AppStrings.filterArticles,
      icon: AppIcons.article,
      type: ItemType.article),
  FilterOption(
      label: AppStrings.filterNotes, icon: AppIcons.description, type: ItemType.note),
  FilterOption(
      label: AppStrings.filterOther,
      icon: AppIcons.moreHoriz,
      type: ItemType.custom),
];

/// Horizontally scrolling filter chips (MOCKUP.md 4.5).
///
/// 32px high, 8px radius, 1px border when unselected, primary fill when
/// selected. Scrolls with no visible scrollbar.
class FilterChipBar extends StatelessWidget {
  const FilterChipBar({
    required this.selectedIndex,
    required this.onSelected,
    this.options = kFilterOptions,
    this.pill = false,
    this.showIcons = true,
    this.showCheckOnSelected = false,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<FilterOption> options;

  /// S07 variant: fully rounded pill chips with 12px labels, no icons.
  final bool pill;

  /// S07 draws only a check icon on the selected chip (MOCKUP.md 4.5).
  final bool showIcons;
  final bool showCheckOnSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.chipHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final FilterOption option = options[index];
          final bool selected = index == selectedIndex;
          return _FilterChip(
            option: option,
            selected: selected,
            pill: pill,
            showIcons: showIcons,
            showCheckOnSelected: showCheckOnSelected,
            onTap: () => onSelected(index),
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.option,
    required this.selected,
    required this.pill,
    required this.showIcons,
    required this.showCheckOnSelected,
    required this.onTap,
  });

  final FilterOption option;
  final bool selected;
  final bool pill;
  final bool showIcons;
  final bool showCheckOnSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color background = selected ? c.primary : c.surface;
    final Color foreground = selected ? c.onPrimary : c.textSecondary;
    final BorderRadius radius =
        pill ? AppRadii.pillRadius : AppRadii.chipRadius;
    final bool showCheck = showCheckOnSelected && selected;

    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: Material(
        color: background,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            height: AppSpacing.chipHeight,
            padding: EdgeInsets.symmetric(
              horizontal: pill && !selected ? 12 : 14,
            ),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? c.primary : c.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (showCheck) ...<Widget>[
                  Icon(AppIcons.check, size: 16, color: foreground),
                  const SizedBox(width: 6),
                ],
                if (showIcons) ...<Widget>[
                  Icon(option.icon, size: 16, color: foreground),
                  const SizedBox(width: 6),
                ],
                Text(
                  option.label,
                  maxLines: 1,
                  style: context.text.chip.copyWith(
                    color: foreground,
                    fontWeight: selected && pill
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
