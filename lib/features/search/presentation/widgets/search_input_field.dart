import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S07 search field: 48px surface field with leading search icon, editable
/// text, clear button, hairline divider and tinted filter button.
///
/// Typing reports through [onChanged] (debounced by the search controller);
/// [onSubmitted] fires on keyboard search; the clear button clears the field.
class SearchInputField extends StatelessWidget {
  const SearchInputField({
    required this.controller,
    required this.onClear,
    required this.onFilterTap,
    this.onChanged,
    this.onSubmitted,
    this.filtersExpanded = false,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onClear;
  final VoidCallback onFilterTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool filtersExpanded;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      height: AppSpacing.inputHeight,
      padding: const EdgeInsets.only(
        left: AppSpacing.x14,
        right: AppSpacing.x2,
      ),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Row(
        children: <Widget>[
          Icon(AppIcons.search, size: 22, color: c.textSecondary),
          const SizedBox(width: AppSpacing.x10),
          Expanded(
            child: TextField(
              controller: controller,
              style: context.text.searchInput.copyWith(color: c.textPrimary),
              cursorColor: c.primary,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                hintText: SearchStrings.searchHint,
                hintStyle: context.text.searchHint.copyWith(
                  color: c.textTertiary,
                ),
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            onPressed: onClear,
            tooltip: SharedStrings.clearSearchTooltip,
            iconSize: 18,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(
              width: AppSpacing.searchActionSize,
              height: AppSpacing.searchActionSize,
            ),
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              minimumSize: const Size(
                AppSpacing.searchActionSize,
                AppSpacing.searchActionSize,
              ),
              padding: EdgeInsets.zero,
            ),
            icon: Icon(AppIcons.cancel, color: c.textTertiary),
          ),
          Container(
            width: AppSpacing.hairline,
            height: AppSpacing.searchDividerHeight,
            color: AppColors.transparent,
          ),
          const SizedBox(width: AppSpacing.xxs),
          _FilterButton(active: filtersExpanded, onTap: onFilterTap),
          const SizedBox(width: AppSpacing.x2),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Tooltip(
      message: SharedStrings.filterTooltip,
      child: Semantics(
        button: true,
        selected: active,
        label: SharedStrings.filterTooltip,
        child: InkResponse(
          onTap: onTap,
          radius: AppSpacing.searchActionRadius,
          child: SizedBox(
            width: AppSpacing.searchActionSize,
            height: AppSpacing.searchActionSize,
            child: Center(
              child: Container(
                width: AppSpacing.searchClearSize,
                height: AppSpacing.searchClearSize,
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: AppRadii.chipRadius,
                ),
                child: Icon(AppIcons.tune, size: 20, color: c.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
