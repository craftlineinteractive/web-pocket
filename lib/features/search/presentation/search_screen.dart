import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../data/dummy/dummy_search.dart';
import '../../../data/dummy/library_loader.dart';
import '../../../data/dummy/library_snapshot.dart';
import '../../../data/models/collection.dart';
import '../../../data/models/saved_item.dart';
import 'widgets/search_filter_accordion.dart';
import 'widgets/search_input_field.dart';
import 'widgets/search_result_tile.dart';

/// S07 - Search.
///
/// Pushed route (the mockup draws no route in or out; the top back arrow is an
/// INVENTED affordance). The designed state is the active "design" query with
/// six static results and the filter accordion. Typing never filters; the
/// field text, chip selection and accordion state are visual only.
class SearchScreen extends StatefulWidget {
  const SearchScreen({this.scopeCollectionId, this.tabIndex, super.key});

  /// Collection scope requested by S04. The mockup shows no scope indicator,
  /// so it is accepted but not rendered (logged in BUILD_LOG.md).
  final String? scopeCollectionId;

  /// Shell tab notifier passed through to S05.
  final ValueNotifier<int>? tabIndex;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final Future<LibrarySnapshot> _future = LibraryLoader.load();
  final TextEditingController _queryController = TextEditingController(
    text: SearchStrings.searchInitialQuery,
  );

  int _selectedChipIndex = 0;
  bool _filtersExpanded = false;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<LibrarySnapshot>(
          future: _future,
          builder: (BuildContext context, AsyncSnapshot<LibrarySnapshot> snap) {
            final LibrarySnapshot? data = snap.data;
            if (data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final List<SavedItem> results = <SavedItem>[
              for (final String id in DummySearch.resultItemIds)
                if (data.itemById(id) != null) data.itemById(id)!,
            ];
            final List<String> collectionNames = data.collections
                .take(3)
                .map((Collection collection) => collection.name)
                .toList(growable: false);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.sm,
                    right: AppSpacing.screenPadding,
                    top: AppSpacing.xxs,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      tooltip: CollectionDetailsStrings.backTooltip,
                      iconSize: 22,
                      icon: Icon(AppIcons.arrowBack, color: c.textPrimary),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    0,
                    AppSpacing.screenPadding,
                    AppSpacing.sm,
                  ),
                  child: SearchInputField(
                    controller: _queryController,
                    filtersExpanded: _filtersExpanded,
                    onClear: () {
                      _queryController.clear();
                      setState(() {});
                    },
                    onFilterTap: () =>
                        setState(() => _filtersExpanded = !_filtersExpanded),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.screenPadding,
                  ),
                  child: FilterChipBar(
                    selectedIndex: _selectedChipIndex,
                    onSelected: (int index) =>
                        setState(() => _selectedChipIndex = index),
                    pill: true,
                    showIcons: false,
                    showCheckOnSelected: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenPadding,
                      0,
                      AppSpacing.screenPadding,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (int i = 0; i < results.length; i++) ...<Widget>[
                          if (i > 0) const SizedBox(height: AppSpacing.listGap),
                          SearchResultTile(
                            item: results[i],
                            onTap: () => AppNavigator.openItem(
                              context,
                              results[i].id,
                              tabIndex: widget.tabIndex,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Divider(
                          height: AppSpacing.hairline,
                          thickness: AppSpacing.dividerThickness,
                          color: c.divider,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SearchFilterAccordion(
                          expanded: _filtersExpanded,
                          onToggle: () => setState(
                            () => _filtersExpanded = !_filtersExpanded,
                          ),
                          collectionNames: collectionNames,
                          // TODO(logic): clear the search filters.
                          onClear: () {},
                          // TODO(logic): apply the search filters.
                          onApply: () {},
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
