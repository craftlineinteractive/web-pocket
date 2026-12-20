import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/error_message.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/models/collection.dart';
import '../providers/collection_actions_controller.dart';

/// S08 - Create Collection bottom sheet, also used in INVENTED edit mode
/// (prefilled name, description and icon; same layout and tokens).
class CreateCollectionSheet extends ConsumerStatefulWidget {
  const CreateCollectionSheet({this.collection, super.key});

  /// Non-null opens the sheet in edit mode for this collection.
  final Collection? collection;

  @override
  ConsumerState<CreateCollectionSheet> createState() =>
      _CreateCollectionSheetState();
}

class _CreateCollectionSheetState extends ConsumerState<CreateCollectionSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late String _selectedIconKey;
  String? _nameError;

  bool get _isEdit => widget.collection != null;

  @override
  void initState() {
    super.initState();
    final Collection? c = widget.collection;
    _nameController = TextEditingController(text: c?.name ?? '');
    _descController = TextEditingController(text: c?.description ?? '');
    _selectedIconKey = c?.iconKey ?? AppIcons.collectionPickerKeys.first;
    _nameController.addListener(() {
      if (_nameError != null && mounted) setState(() => _nameError = null);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final controller = ref.read(collectionActionsControllerProvider.notifier);
    if (ref.read(collectionActionsControllerProvider).isLoading) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final Collection? saved = _isEdit
          ? await controller.update(
              widget.collection!.id,
              name: _nameController.text,
              iconKey: _selectedIconKey,
              description: _descController.text,
            )
          : await controller.create(
              _nameController.text,
              _selectedIconKey,
              description: _descController.text,
            );
      if (saved == null || !mounted) return;
      Navigator.of(context).pop(saved);
      AppFeedback.showOn(
        messenger,
        context,
        _isEdit
            ? CollectionsStrings.collectionsUpdatedMessage
            : CollectionsStrings.collectionsCreatedMessage,
      );
    } catch (error) {
      if (mounted) setState(() => _nameError = messageForError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final bool submitting = ref.watch(
      collectionActionsControllerProvider.select((state) => state.isLoading),
    );
    final double maxBodyHeight = MediaQuery.sizeOf(context).height * 0.65;
    final List<String> iconKeys = <String>[
      ...AppIcons.collectionPickerKeys,
      if (!AppIcons.collectionPickerKeys.contains(_selectedIconKey))
        _selectedIconKey,
    ];

    return AppBottomSheet(
      title: _isEdit
          ? CollectionsStrings.collectionsEditTitle
          : CollectionsStrings.createCollectionTitle,
      subtitle: _isEdit
          ? CollectionsStrings.collectionsEditSubtitle
          : CollectionsStrings.createCollectionSubtitle,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxBodyHeight),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    CollectionsStrings.createCollectionNameLabel,
                    style: context.text.fieldLabel.copyWith(
                      color: c.textPrimary,
                    ),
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
                  border: appBorder(_nameError != null ? c.error : c.border),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(AppIcons.folder, size: 20, color: c.textSecondary),
                    const SizedBox(width: AppSpacing.x10),
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        style: context.text.bodyMd.copyWith(
                          color: c.textPrimary,
                        ),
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
              if (_nameError != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  _nameError!,
                  style: context.text.bodySm.copyWith(color: c.error),
                ),
              ],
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
                      style: context.text.bodySm.copyWith(
                        color: c.textTertiary,
                      ),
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
                  controller: _descController,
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    for (final String key in iconKeys) ...<Widget>[
                      if (key != iconKeys.first)
                        const SizedBox(width: AppSpacing.xs),
                      SizedBox(
                        width: AppSpacing.minTapTarget,
                        child: _IconPickerButton(
                          iconKey: key,
                          selected: key == _selectedIconKey,
                          onTap: () => setState(() => _selectedIconKey = key),
                        ),
                      ),
                    ],
                  ],
                ),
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
                      label: _isEdit
                          ? CollectionsStrings.collectionsSaveChanges
                          : CollectionsStrings.createCollectionSubmit,
                      icon: _isEdit ? AppIcons.check : AppIcons.add,
                      iconSize: 18,
                      onPressed: submitting ? null : _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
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
