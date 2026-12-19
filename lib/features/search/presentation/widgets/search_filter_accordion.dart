import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/filter_chip_bar.dart';

/// S07 "Filter Interaction Reference" accordion.
///
/// Expand/collapse and the selected chips are visual state only; Clear and
/// Apply are `TODO(logic)` stubs and never filter the result list.
class SearchFilterAccordion extends StatefulWidget {
  const SearchFilterAccordion({
    required this.expanded,
    required this.onToggle,
    required this.collectionNames,
    required this.onClear,
    required this.onApply,
    super.key,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final List<String> collectionNames;
  final VoidCallback onClear;
  final VoidCallback onApply;

  @override
  State<SearchFilterAccordion> createState() => _SearchFilterAccordionState();
}

class _SearchFilterAccordionState extends State<SearchFilterAccordion> {
  static const List<String> _dateOptions = <String>[
    SearchStrings.searchDateAnyTime,
    SearchStrings.searchDateToday,
    SearchStrings.searchDateLast7Days,
    SearchStrings.searchDateLast30Days,
  ];

  int _typeIndex = 0;
  int _dateIndex = 0;
  int _collectionIndex = 0;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final List<String> typeOptions = kFilterOptions
        .map((FilterOption o) => o.label)
        .toList(growable: false);
    final List<String> collectionOptions = <String>[
      SearchStrings.searchAllCollections,
      ...widget.collectionNames,
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: appCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            button: true,
            expanded: widget.expanded,
            child: InkWell(
              onTap: widget.onToggle,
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
                      turns: widget.expanded ? 0.5 : 0,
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
          if (widget.expanded) ...<Widget>[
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
              onSelected: (int i) => setState(() => _typeIndex = i),
            ),
            const SizedBox(height: AppSpacing.sm),
            _FilterSection(
              label: SearchStrings.searchFilterDateSaved,
              options: _dateOptions,
              selectedIndex: _dateIndex,
              onSelected: (int i) => setState(() => _dateIndex = i),
            ),
            const SizedBox(height: AppSpacing.sm),
            _FilterSection(
              label: SearchStrings.searchFilterCollection,
              options: collectionOptions,
              selectedIndex: _collectionIndex,
              onSelected: (int i) => setState(() => _collectionIndex = i),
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
                  onPressed: widget.onClear,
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
                    onTap: widget.onApply,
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
