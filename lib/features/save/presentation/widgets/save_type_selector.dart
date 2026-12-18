import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S06 content-type segmented selector: Link / Note / Custom.
///
/// Purely visual selection. Only the Link form is designed; Note and Custom
/// switch the selected segment and keep the same form.
class SaveTypeSelector extends StatelessWidget {
  const SaveTypeSelector({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppStrings.saveTypePrompt,
          style: context.text.uppercaseLabel.copyWith(color: c.textTertiary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          padding: const EdgeInsets.all(AppSpacing.xxs),
          decoration: BoxDecoration(
            color: c.surfaceAlt,
            borderRadius: AppRadii.cardRadius,
            border: appBorder(c.border),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _TypeButton(
                  icon: AppIcons.link,
                  label: AppStrings.saveTypeLink,
                  selected: selectedIndex == 0,
                  onTap: () => onSelected(0),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _TypeButton(
                  icon: AppIcons.editNote,
                  label: AppStrings.saveTypeNote,
                  selected: selectedIndex == 1,
                  onTap: () => onSelected(1),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _TypeButton(
                  icon: AppIcons.addCircle,
                  label: AppStrings.saveTypeCustom,
                  selected: selectedIndex == 2,
                  onTap: () => onSelected(2),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color foreground = selected ? c.onPrimary : c.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? c.primary : AppColors.transparent,
        borderRadius: AppRadii.chipRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.chipRadius,
          child: Container(
            height: AppSpacing.minTapTarget,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            decoration: BoxDecoration(
              borderRadius: AppRadii.chipRadius,
              border: Border.all(
                color: selected ? c.primary : AppColors.transparent,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.fieldLabel.copyWith(
                      color: foreground,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w500,
                    ),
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
