import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_back_header.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/dummy/library_loader.dart';
import '../../../data/dummy/library_snapshot.dart';
import '../../../data/models/collection.dart';
import '../../../data/models/tag.dart';
import 'widgets/save_collection_section.dart';
import 'widgets/save_content_type_section.dart';
import 'widgets/save_details_section.dart';
import 'widgets/save_link_card.dart';
import 'widgets/save_options_card.dart';
import 'widgets/save_type_selector.dart';

/// S06 - Save New Content.
///
/// The Link form is designed in the mockup; Note and Custom only switch the
/// selected segment and keep the same visual form. Every field is editable
/// visual state and nothing is persisted: "Save to Library" closes the screen
/// and non-navigation taps are `TODO(logic)` stubs.
class SaveContentScreen extends StatefulWidget {
  const SaveContentScreen({
    this.preselectedCollectionId,
    this.tabIndex,
    super.key,
  });

  /// Collection preselected by S04 "Add Content" (visual only).
  final String? preselectedCollectionId;

  /// Shell tab notifier, used by the bottom navigation.
  final ValueNotifier<int>? tabIndex;

  @override
  State<SaveContentScreen> createState() => _SaveContentScreenState();
}

class _SaveContentScreenState extends State<SaveContentScreen> {
  /// Mockup default preselection when no collection is passed.
  static const String _defaultCollectionId = 'col-work-resources';
  static const List<String> _initialTagIds = <String>[
    'tag-design',
    'tag-tokens',
  ];

  late final Future<LibrarySnapshot> _future = LibraryLoader.load();
  late final TextEditingController _urlController = TextEditingController(
    text: AppStrings.saveUrlInitial,
  );
  late final TextEditingController _titleController = TextEditingController(
    text: AppStrings.saveTitleInitial,
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: AppStrings.saveDescriptionInitial);

  int _selectedType = 0;
  bool _favorite = true;
  final List<String> _tagIds = List<String>.of(_initialTagIds);

  @override
  void dispose() {
    _urlController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LibrarySnapshot>(
      future: _future,
      builder: (BuildContext context, AsyncSnapshot<LibrarySnapshot> snap) {
        final LibrarySnapshot? data = snap.data;
        if (data == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final Collection? preselected = data.collectionById(
              widget.preselectedCollectionId,
            ) ??
            data.collectionById(_defaultCollectionId) ??
            (data.collections.isEmpty ? null : data.collections.first);
        final List<Tag> tags = data.tags
            .where((Tag tag) => _tagIds.contains(tag.id))
            .toList(growable: false);

        return Scaffold(
          body: Column(
            children: <Widget>[
              AppBackHeader(
                title: AppStrings.saveTitle,
                subtitle: AppStrings.saveSubtitle,
                showBack: false,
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
                      SaveTypeSelector(
                        selectedIndex: _selectedType,
                        onSelected: (int index) =>
                            setState(() => _selectedType = index),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SaveLinkCard(
                        urlController: _urlController,
                        // TODO(logic): paste a URL from the clipboard.
                        onPasteTap: () {},
                        // TODO(logic): read a URL from the clipboard.
                        onPasteClipboardTap: () {},
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SaveContentTypeSection(
                        // TODO(logic): open the content type picker.
                        onTap: () {},
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SaveDetailsSection(
                        titleController: _titleController,
                        descriptionController: _descriptionController,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SaveCollectionSection(
                        collectionName: preselected?.name ?? '',
                        itemCount: preselected == null
                            ? 0
                            : data.countInCollection(preselected.id),
                        // TODO(logic): open the collection picker.
                        onPickerTap: () {},
                        onCreateCollectionTap: () =>
                            AppNavigator.showCreateCollectionSheet(context),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SaveOptionsCard(
                        favorite: _favorite,
                        onFavoriteChanged: (bool value) =>
                            setState(() => _favorite = value),
                        tags: tags,
                        onRemoveTag: (Tag tag) =>
                            setState(() => _tagIds.remove(tag.id)),
                        // TODO(logic): open the tag picker.
                        onAddTagTap: () {},
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      PrimaryButton(
                        label: AppStrings.saveToLibrary,
                        icon: AppIcons.bookmark,
                        height: AppSpacing.tallFieldHeight,
                        // TODO(logic): validate and save the new content.
                        onPressed: () => Navigator.of(context).pop(),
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
        );
      },
    );
  }
}
