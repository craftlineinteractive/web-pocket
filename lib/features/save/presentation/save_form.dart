import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/error_message.dart';
import '../../../core/widgets/app_back_header.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/collection_picker_sheet.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/tag_editor_sheet.dart';
import '../../../data/domain/domain_exceptions.dart';
import '../../../data/domain/type_detector.dart';
import '../../../data/domain/validators.dart';
import '../../../data/models/collection_summary.dart';
import '../../../data/models/item_type.dart';
import '../../../data/models/new_item.dart';
import '../../../data/models/saved_item.dart';
import '../../collections/providers/collections_providers.dart';
import '../providers/save_item_controller.dart';
import 'widgets/content_type_picker_sheet.dart';
import 'widgets/save_collection_section.dart';
import 'widgets/save_content_type_section.dart';
import 'widgets/save_details_section.dart';
import 'widgets/save_link_card.dart';
import 'widgets/save_options_card.dart';
import 'widgets/save_type_selector.dart';

part 'save_form_actions.dart';

/// S06 form used for both create and edit (INVENTED C2: edit mode reuses the
/// same layout; the type selector is hidden and the type cannot change).
class SaveForm extends ConsumerStatefulWidget {
  const SaveForm({
    this.initialItem,
    this.preselectedCollectionId,
    this.tabIndex,
    super.key,
  });

  final SavedItem? initialItem;
  final String? preselectedCollectionId;
  final ValueNotifier<int>? tabIndex;

  @override
  ConsumerState<SaveForm> createState() => _SaveFormState();
}

class _SaveFormState extends ConsumerState<SaveForm> {
  late final TextEditingController _urlController;
  late final TextEditingController _titleController;
  late final TextEditingController _descController;

  int _segment = 0;
  ItemType _type = ItemType.website;
  bool _typeTouched = false;
  String? _collectionId;
  bool _favorite = false;
  List<String> _tagNames = <String>[];
  String? _urlError;
  String? _titleError;
  String? _descError;
  String _initial = '';
  bool _saved = false;

  bool get _isEdit => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    final SavedItem? item = widget.initialItem;
    _segment = item == null
        ? 0
        : item.type == ItemType.note
        ? 1
        : item.type == ItemType.custom
        ? 2
        : 0;
    _type = item?.type ?? ItemType.website;
    _collectionId = item?.collectionId ?? widget.preselectedCollectionId;
    _favorite = item?.isFavorite ?? false;
    _tagNames = item == null
        ? <String>[]
        : item.tags.map((tag) => tag.name).toList();
    _urlController = TextEditingController(text: item?.url ?? '');
    _titleController = TextEditingController(text: item?.title ?? '');
    _descController = TextEditingController(text: item?.description ?? '');
    _urlController.addListener(_onFieldChanged);
    _titleController.addListener(_onFieldChanged);
    _descController.addListener(_onFieldChanged);
    _initial = _snapshot();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  String _snapshot() => <String>[
    '$_segment',
    _type.name,
    _urlController.text,
    _titleController.text,
    _descController.text,
    _collectionId ?? '',
    '$_favorite',
    _tagNames.join('\u0001'),
  ].join('\u0002');

  bool get _dirty => _snapshot() != _initial;

  void _refresh(VoidCallback fn) => setState(fn);

  void _onFieldChanged() {
    if (!mounted) return;
    setState(() {
      if (_segment == 0 && !_typeTouched) {
        _type = detectItemTypeFromUrl(_urlController.text);
      }
      if (_urlError != null) _urlError = null;
    });
  }

  void _selectSegment(int index) {
    setState(() {
      _segment = index;
      _urlError = null;
      _titleError = null;
      _typeTouched = false;
      if (index == 1) _type = ItemType.note;
      if (index == 2) _type = ItemType.custom;
      if (index == 0) _type = detectItemTypeFromUrl(_urlController.text);
    });
  }

  void _showError(ValidationException error) {
    if (!mounted) return;
    setState(() {
      if (error.field == 'url') _urlError = messageForError(error);
      if (error.field == 'title') _titleError = messageForError(error);
      if (error.field == 'description' || error.field == 'tag') {
        _descError = messageForError(error);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool submitting = ref.watch(
      saveItemControllerProvider.select((state) => state.isLoading),
    );
    final AsyncValue<List<CollectionSummary>> collectionsAsync = ref.watch(
      collectionsProvider,
    );
    final List<CollectionSummary> collections =
        collectionsAsync.asData?.value ?? const <CollectionSummary>[];
    CollectionSummary? selected;
    for (final CollectionSummary summary in collections) {
      if (summary.collection.id == _collectionId) selected = summary;
    }
    final bool showLink = _segment != 1;
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);

    return PopScope(
      canPop: !_dirty || _saved,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop || _saved || submitting) return;
        _confirmDiscard();
      },
      child: Scaffold(
        body: Column(
          children: <Widget>[
            AppBackHeader(
              title: _isEdit
                  ? SaveStrings.saveEditTitle
                  : SaveStrings.saveTitle,
              subtitle: _isEdit
                  ? SaveStrings.saveEditSubtitle
                  : SaveStrings.saveSubtitle,
              backgroundColor: context.colors.background,
              onProTap: () => AppNavigator.openSubscription(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.lg,
                  AppSpacing.screenPadding,
                  AppSpacing.formBottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (!_isEdit) ...<Widget>[
                      SaveTypeSelector(
                        selectedIndex: _segment,
                        onSelected: _selectSegment,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    if (showLink) ...<Widget>[
                      SaveLinkCard(
                        urlController: _urlController,
                        errorText: _urlError,
                        onPasteTap: _paste,
                        onPasteClipboardTap: _paste,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    if (_segment == 0) ...<Widget>[
                      SaveContentTypeSection(
                        onTap: _pickType,
                        label: SaveStrings.saveContentTypeAutomatic,
                        badge: ContentTypePickerSheet.labelFor(_type),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    SaveDetailsSection(
                      titleController: _titleController,
                      descriptionController: _descController,
                      titleError: _titleError,
                      descriptionError: _descError,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SaveCollectionSection(
                      collectionName: selected?.collection.name,
                      itemCount: selected?.itemCount ?? 0,
                      onPickerTap: _pickCollection,
                      onCreateCollectionTap: () async {
                        final created =
                            await AppNavigator.showCreateCollectionSheet(
                              context,
                            );
                        if (created != null && mounted) {
                          setState(() => _collectionId = created.id);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SaveOptionsCard(
                      favorite: _favorite,
                      onFavoriteChanged: (bool value) =>
                          setState(() => _favorite = value),
                      tags: _tagNames,
                      onRemoveTag: (String tag) =>
                          setState(() => _tagNames.remove(tag)),
                      onAddTagTap: _editTags,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: _isEdit
                          ? SaveStrings.saveChanges
                          : SaveStrings.saveToLibrary,
                      icon: _isEdit ? AppIcons.check : AppIcons.bookmark,
                      height: textScale > 1.15
                          ? AppSpacing.tallFieldHeight
                          : AppSpacing.primaryButtonHeight,
                      onPressed: submitting ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          selectedIndex: AppNavigator.homeTab,
          onSelected: (int index) =>
              AppNavigator.switchTab(context, widget.tabIndex, index),
        ),
      ),
    );
  }
}
