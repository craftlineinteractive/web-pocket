import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_text_field.dart';

/// S06 "Add a Link" card: heading, helper, URL field with Paste button and
/// the "Paste from Clipboard" quick action.
class SaveLinkCard extends StatelessWidget {
  const SaveLinkCard({
    required this.urlController,
    required this.onPasteTap,
    required this.onPasteClipboardTap,
    super.key,
  });

  final TextEditingController urlController;

  /// TODO(logic) callbacks; both are empty in the UI-only phase.
  final VoidCallback onPasteTap;
  final VoidCallback onPasteClipboardTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadii.largeCardRadius,
        border: appBorder(c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppStrings.saveAddLinkTitle,
            style: context.text.cardHeading.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.saveAddLinkHelper,
            style: context.text.bodyCompact.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: urlController,
            hint: AppStrings.saveUrlHint,
            prefixIcon: AppIcons.link,
            height: AppSpacing.urlFieldHeight,
            backgroundColor: c.surfaceAlt,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            suffix: _PasteButton(onTap: onPasteTap),
          ),
          const SizedBox(height: AppSpacing.xs),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool stack = constraints.maxWidth < 300 || textScale > 1.15;
              final Widget pasteLink = Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  button: true,
                  child: InkWell(
                    onTap: onPasteClipboardTap,
                    borderRadius: AppRadii.chipRadius,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            AppIcons.contentPasteGo,
                            size: 15,
                            color: c.primary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              AppStrings.savePasteClipboard,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySm.copyWith(
                                color: c.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              final Widget helper = Text(
                AppStrings.savePasteHelper,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: stack ? TextAlign.start : TextAlign.end,
                style: context.text.meta.copyWith(color: c.textTertiary),
              );
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[pasteLink, helper],
                );
              }
              return Row(
                children: <Widget>[
                  Flexible(child: pasteLink),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(child: helper),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PasteButton extends StatelessWidget {
  const _PasteButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Semantics(
      button: true,
      label: AppStrings.savePaste,
      child: Material(
        color: c.surface,
        borderRadius: AppRadii.chipRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.chipRadius,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x10,
              vertical: AppSpacing.x5,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadii.chipRadius,
              border: appBorder(c.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(AppIcons.contentPaste, size: 13, color: c.primary),
                const SizedBox(width: 4),
                Text(
                  AppStrings.savePaste,
                  maxLines: 1,
                  style: context.text.badge.copyWith(color: c.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
