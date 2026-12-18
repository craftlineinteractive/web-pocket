import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S07 search field: 48px surface field with leading search icon, editable
/// text, clear button, hairline divider and tinted filter button.
///
/// Typing never filters anything (UI-only phase); the clear button only
/// clears the visual field text.
class SearchInputField extends StatelessWidget {
  const SearchInputField({
    required this.controller,
    required this.onClear,
    required this.onFilterTap,
    this.filtersExpanded = false,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onClear;
  final VoidCallback onFilterTap;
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
        color: c.surface,
        borderRadius: AppRadii.cardRadius,
        border: appBorder(c.border),
      ),
      child: Row(
        children: <Widget>[
          Icon(AppIcons.search, size: 22, color: c.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              style: context.text.searchInput.copyWith(color: c.textPrimary),
              cursorColor: c.primary,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: AppStrings.searchHint,
                hintStyle:
                    context.text.searchHint.copyWith(color: c.textTertiary),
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
            tooltip: AppStrings.clearSearchTooltip,
            iconSize: 18,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              minimumSize: const Size(44, 44),
              padding: EdgeInsets.zero,
            ),
            icon: Icon(AppIcons.cancel, color: c.textTertiary),
          ),
          Container(width: 1, height: 16, color: c.divider),
          const SizedBox(width: 4),
          _FilterButton(
            active: filtersExpanded,
            onTap: onFilterTap,
          ),
          const SizedBox(width: 2),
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
      message: AppStrings.filterTooltip,
      child: Semantics(
        button: true,
        selected: active,
        label: AppStrings.filterTooltip,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Container(
                width: 28,
                height: 28,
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
