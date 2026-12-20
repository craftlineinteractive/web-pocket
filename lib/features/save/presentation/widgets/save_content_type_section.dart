import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S06 "Content Type" automatic-classification row + helper caption.
///
/// The row is a select-looking control; a tap opens [ContentTypePickerSheet]
/// in create mode and is hidden in edit mode.
class SaveContentTypeSection extends StatelessWidget {
  const SaveContentTypeSection({
    required this.onTap,
    this.label = SaveStrings.saveContentTypeAutomatic,
    this.badge = SaveStrings.saveContentTypeBadge,
    super.key,
  });

  final VoidCallback onTap;

  /// INVENTED (C2): selected type label shown in the badge slot.
  final String label;
  final String badge;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          SaveStrings.saveContentTypeLabel,
          style: context.text.fieldLabel.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          button: true,
          label: SaveStrings.saveContentTypeLabel,
          child: Material(
            color: c.surfaceAlt,
            borderRadius: AppRadii.inputRadius,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppRadii.inputRadius,
              child: Container(
                height: AppSpacing.inputHeight,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x14),
                decoration: BoxDecoration(borderRadius: AppRadii.inputRadius),
                child: Row(
                  children: <Widget>[
                    Icon(AppIcons.autoAwesome, size: 18, color: c.primary),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMd.copyWith(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.x2,
                        ),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: AppRadii.pillRadius,
                        ),
                        child: Text(
                          badge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.meta.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(AppIcons.expandMore, size: 20, color: c.textTertiary),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          child: Text(
            SaveStrings.saveContentTypeHelper,
            style: context.text.bodySm.copyWith(color: c.textTertiary),
          ),
        ),
      ],
    );
  }
}
