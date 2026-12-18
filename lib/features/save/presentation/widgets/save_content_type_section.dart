import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// S06 "Content Type" automatic-classification row + helper caption.
///
/// The row is a select-looking control; its tap is a `TODO(logic)` stub.
class SaveContentTypeSection extends StatelessWidget {
  const SaveContentTypeSection({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppStrings.saveContentTypeLabel,
          style: context.text.fieldLabel.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          button: true,
          label: AppStrings.saveContentTypeLabel,
          child: Material(
            color: c.surface,
            borderRadius: AppRadii.cardRadius,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppRadii.cardRadius,
              child: Container(
                height: AppSpacing.inputHeight,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x14,
                ),
                decoration: BoxDecoration(
                  borderRadius: AppRadii.cardRadius,
                  border: appBorder(c.border),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(AppIcons.autoAwesome, size: 18, color: c.primary),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        AppStrings.saveContentTypeAutomatic,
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
                          color: c.surfaceAlt,
                          borderRadius: AppRadii.tinyRadius,
                          border: appBorder(c.border),
                        ),
                        child: Text(
                          AppStrings.saveContentTypeBadge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              context.text.meta.copyWith(color: c.textSecondary),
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
            AppStrings.saveContentTypeHelper,
            style: context.text.bodySm.copyWith(color: c.textTertiary),
          ),
        ),
      ],
    );
  }
}
