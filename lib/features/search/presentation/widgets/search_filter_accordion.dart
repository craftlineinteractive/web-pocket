import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/filter_chip_bar.dart';
import '../../../../data/models/collection.dart';
import '../../../../data/models/item_filter.dart';
import '../../../../data/models/item_type.dart';

/// S07 "Filter Interaction Reference" accordion.
///
/// Controlled by [draftFilter]: selections only take effect when Apply calls
/// back to the controller. Clear resets applied and draft filters.
class SearchFilterAccordion extends StatelessWidget {
  const SearchFilterAccordion({
    required this.expanded,
    required this.onToggle,
    required this.collections,
    required this.draftFilter,
    required this.onTypeSelected,
    required this.onDateSelected,
    required this.onCollectionSelected,
    required this.onClear,
    required this.onApply,
    super.key,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final List<Collection> collections;
  final ItemFilter draftFilter;
  final ValueChanged<ItemType?> onTypeSelected;
  final ValueChanged<DateSavedFilter> onDateSelected;
  final ValueChanged<String?> onCollectionSelected;
  final VoidCallback onClear;
  final VoidCallback onApply;

  static const List<String> _dateOptions = <String>[
    SearchStrings.searchDateAnyTime,
    SearchStrings.searchDateToday,
    SearchStrings.searchDateLast7Days,
    SearchStrings.searchDateLast30Days,
  ];

  int get _typeIndex {
    if (draftFilter.types.length != 1) return 0;
    final ItemType type = draftFilter.types.first;
    final int index = kFilterOptions.indexWhere(
      (FilterOption option) => option.type == type,
    );
    return index < 0 ? 0 : index;
  }

  int get _collectionIndex {
    final String? id = draftFilter.collectionId;
    if (id == null) return 0;
    final int index = collections.indexWhere(
      (Collection collection) => collection.id == id,
    );
    return index < 0 ? 0 : index + 1;
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final List<String> typeOptions = kFilterOptions
        .map((FilterOption o) => o.label)
        .toList(growable: false);
    final List<String> collectionOptions = <String>[
      SearchStrings.searchAllCollections,
      ...collections.map((Collection collection) => collection.name),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: appCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            button: true,
            expanded: expanded,
            child: InkWell(
              onTap: onToggle,
              borderRadius: AppRadii.chipRadius,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                child: Row(
                  children: <Widget>[
                    Icon(AppIcons.tune, size: 16, color: c.primary),
                    const SizedBox(width: AppSpacing.x6),
                    Expanded(
                      child: Text(
                        SearchStrings.searchFilterReferenceTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.chip.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: Icon(
                        AppIcons.expandMore,
                        size: 18,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded) ...<Widget>[
            const SizedBox(height: AppSpacing.x10),
            Divider(
              height: AppSpacing.hairline,
              thickness: AppSpacing.dividerThickness,
              color: c.divider,
            ),
            const SizedBox(height: AppSpacing.sm),
            _FilterSection(
              label: SearchStrings.searchFilterContentType,
              options: typeOptions,
              selectedIndex: _typeIndex,
              onSelected: (int i) => onTypeSelected(kFilterOptions[i].type),
            ),
            const SizedBox(height: AppSpacing.sm),
            _FilterSection(
              label: SearchStrings.searchFilterDateSaved,
              options: _dateOptions,
              selectedIndex: draftFilter.dateSaved.index,
              onSelected: (int i) => onDateSelected(DateSavedFilter.values[i]),
            ),
            const SizedBox(height: AppSpacing.sm),
            _FilterSection(
              label: SearchStrings.searchFilterCollection,
              options: collectionOptions,
              selectedIndex: _collectionIndex,
              onSelected: (int i) =>
                  onCollectionSelected(i == 0 ? null : collections[i - 1].id),
            ),
            const SizedBox(height: AppSpacing.x10),
            Divider(
              height: AppSpacing.hairline,
              thickness: AppSpacing.dividerThickness,
              color: c.divider,
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                TextButton(
                  onPressed: onClear,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(
                      AppSpacing.compactMinButtonWidth,
                      AppSpacing.compactMinButtonHeight,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    foregroundColor: c.textSecondary,
                  ),
                  child: Text(
                    SearchStrings.searchClearAction,
                    style: context.text.bodySm.copyWith(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Material(
                  color: c.primary,
                  borderRadius: AppRadii.chipRadius,
                  child: InkWell(
                    onTap: onApply,
                    borderRadius: AppRadii.chipRadius,
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.accordionMinHeight,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x14,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        SearchStrings.searchApplyAction,
                        style: context.text.bodySm.copyWith(
                          color: c.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.label,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: context.text.uppercaseLabel.copyWith(color: c.textTertiary),
        ),
        const SizedBox(height: AppSpacing.x6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            for (int i = 0; i < options.length; i++)
              _SmallChip(
                label: options[i],
                selected: i == selectedIndex,
                onTap: () => onSelected(i),
              ),
          ],
        ),
      ],
    );
  }
}

class _SmallChip extends StatelessWidget {
  const _SmallChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color foreground = selected ? c.primary : c.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? c.primaryContainer : c.surfaceAlt,
        borderRadius: AppRadii.pillRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.pillRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xxs,
            ),
            child: Text(
              label,
              maxLines: 1,
              style: context.text.badge.copyWith(
                color: foreground,
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
