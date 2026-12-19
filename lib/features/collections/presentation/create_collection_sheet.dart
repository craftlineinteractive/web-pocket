import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/primary_button.dart';

/// S08 - Create Collection bottom sheet.
///
/// Visual-only form: the name and description fields are real text inputs but
/// nothing is persisted, and "Create Collection" / "Cancel" just close the
/// sheet. The selected icon is local visual state.
class CreateCollectionSheet extends StatefulWidget {
  const CreateCollectionSheet({super.key});

  @override
  State<CreateCollectionSheet> createState() => _CreateCollectionSheetState();
}

class _CreateCollectionSheetState extends State<CreateCollectionSheet> {
  String _selectedIconKey = AppIcons.collectionPickerKeys.first;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final double maxBodyHeight = MediaQuery.sizeOf(context).height * 0.65;

    return AppBottomSheet(
      title: CollectionsStrings.createCollectionTitle,
      subtitle: CollectionsStrings.createCollectionSubtitle,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxBodyHeight),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  CollectionsStrings.createCollectionNameLabel,
                  style: context.text.fieldLabel.copyWith(color: c.textPrimary),
                ),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  CollectionsStrings.createCollectionNameRequired,
                  style: context.text.fieldLabel.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x6),
            Container(
              height: AppSpacing.compactFieldHeight,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x14),
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                borderRadius: AppRadii.cardRadius,
                border: appBorder(c.border),
              ),
              child: Row(
                children: <Widget>[
                  Icon(AppIcons.folder, size: 20, color: c.textSecondary),
                  const SizedBox(width: AppSpacing.x10),
                  Expanded(
                    child: TextField(
                      style: context.text.bodyMd.copyWith(color: c.textPrimary),
                      cursorColor: c.primary,
                      textInputAction: TextInputAction.next,
                      decoration: _fieldDecoration(
                        context,
                        CollectionsStrings.createCollectionNameHint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    CollectionsStrings.createCollectionDescLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.fieldLabel.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    CollectionsStrings.createCollectionOptional,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: context.text.bodySm.copyWith(color: c.textTertiary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x6),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.x14,
                vertical: AppSpacing.x10,
              ),
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                borderRadius: AppRadii.cardRadius,
                border: appBorder(c.border),
              ),
              child: TextField(
                maxLines: 2,
                minLines: 2,
                style: context.text.bodyMd.copyWith(color: c.textPrimary),
                cursorColor: c.primary,
                decoration: _fieldDecoration(
                  context,
                  CollectionsStrings.createCollectionDescHint,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              CollectionsStrings.createCollectionIconLabel,
              style: context.text.fieldLabel.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: <Widget>[
                for (final String key
                    in AppIcons.collectionPickerKeys) ...<Widget>[
                  if (key != AppIcons.collectionPickerKeys.first)
                    const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: _IconPickerButton(
                      iconKey: key,
                      selected: key == _selectedIconKey,
                      onTap: () => setState(() => _selectedIconKey = key),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            Row(
              children: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, AppSpacing.minTapTarget),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                  ),
                  child: Text(
                    CollectionsStrings.createCollectionCancel,
                    style: context.text.button.copyWith(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: PrimaryButton(
                    label: CollectionsStrings.createCollectionSubmit,
                    icon: AppIcons.add,
                    iconSize: 18,
                    // TODO(logic): validate and save the new collection.
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(BuildContext context, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: context.text.bodyMd.copyWith(
        color: context.colors.textTertiary,
      ),
      filled: false,
      isDense: true,
      contentPadding: EdgeInsets.zero,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
    );
  }
}

class _IconPickerButton extends StatelessWidget {
  const _IconPickerButton({
    required this.iconKey,
    required this.selected,
    required this.onTap,
  });

  final String iconKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final String label = AppIcons.collectionPickerLabel(iconKey);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: selected ? c.primaryContainer : c.surfaceAlt,
          borderRadius: AppRadii.cardRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.cardRadius,
            child: Container(
              height: AppSpacing.minTapTarget,
              decoration: BoxDecoration(
                borderRadius: AppRadii.cardRadius,
                border: Border.all(
                  color: selected ? c.primary : c.border,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Icon(
                AppIcons.forCollection(iconKey, filled: selected),
                size: 22,
                color: selected ? c.primary : c.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
