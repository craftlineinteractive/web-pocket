import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/item_action_menu.dart';
import '../../../core/widgets/tag_chip.dart';
import '../../../data/models/collection.dart';
import '../../../data/models/collection_summary.dart';
import '../../../data/models/item_type.dart';
import '../../../data/models/saved_item.dart';
import '../../../data/models/tag.dart';
import '../../collections/providers/collections_providers.dart';
import '../../library/providers/library_providers.dart';
import '../providers/search_providers.dart';
import 'widgets/search_filter_accordion.dart';
import 'widgets/search_initial_state.dart';
import 'widgets/search_input_field.dart';
import 'widgets/search_result_tile.dart';

/// S07 - Search.
///
/// Pushed route (the top back arrow is an INVENTED affordance). The search
/// field, quick type chips, filter accordion, result list, recent searches and
/// suggestions are wired to [SearchStateController] and SQL search. Opened
/// from S01-S03 with the filter accordion expanded, or from S04 scoped to one
/// collection.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    this.scopeCollectionId,
    this.tabIndex,
    this.openFiltersExpanded = false,
    super.key,
  });

  final String? scopeCollectionId;
  final ValueNotifier<int>? tabIndex;
  final bool openFiltersExpanded;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _queryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(searchControllerProvider.notifier)
          .initialise(
            scopeCollectionId: widget.scopeCollectionId,
            openFilters: widget.openFiltersExpanded,
          );
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _openResult(SavedItem item) {
    ref.read(searchControllerProvider.notifier).openResult();
    AppNavigator.openItem(context, item.id, tabIndex: widget.tabIndex);
  }

  void _setFieldText(String query) {
    _queryController.text = query;
    _queryController.selection = TextSelection.collapsed(offset: query.length);
  }

  static int _chipIndex(Set<ItemType> types) {
    if (types.length != 1) return 0;
    final int index = kFilterOptions.indexWhere(
      (FilterOption option) => option.type == types.first,
    );
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final SearchState state = ref.watch(searchControllerProvider);
    final SearchStateController controller = ref.read(
      searchControllerProvider.notifier,
    );
    final AsyncValue<List<SavedItem>> results = ref.watch(
      searchResultsProvider,
    );
    final AsyncValue<List<String>> recent = ref.watch(searchHistoryProvider);
    final AsyncValue<List<Tag>> topTags = ref.watch(topTagsProvider);
    final AsyncValue<Map<ItemType, int>> typeCounts = ref.watch(
      itemCountsByTypeProvider,
    );
    final List<Collection> collections =
        ref
            .watch(collectionsProvider)
            .value
            ?.map((CollectionSummary summary) => summary.collection)
            .toList(growable: false) ??
        const <Collection>[];
    final String? scopeId = state.scopeCollectionId;
    final Collection? scopeCollection = scopeId == null
        ? null
        : ref.watch(collectionByIdProvider(scopeId)).value;

    return Scaffold(
      body: SafeArea(
        child: Column(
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
                filtersExpanded: state.filtersExpanded,
                onChanged: controller.onQueryChanged,
                onSubmitted: (_) => controller.submit(),
                onClear: () {
                  _queryController.clear();
                  controller.clearInput();
                },
                onFilterTap: controller.toggleFilters,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.screenPadding),
              child: FilterChipBar(
                selectedIndex: _chipIndex(state.filter.types),
                onSelected: (int index) =>
                    controller.setTypeFilter(kFilterOptions[index].type),
                pill: true,
                showIcons: false,
                showCheckOnSelected: true,
              ),
            ),
            if (state.hasScopeCollection && scopeCollection != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.xs,
                  0,
                  0,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    label: SearchStrings.searchRemoveScopeTooltip,
                    child: TagChip(
                      label: scopeCollection.name,
                      prefix: '',
                      onRemove: controller.removeScopeCollection,
                    ),
                  ),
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
                    if (!state.hasActiveQuery)
                      SearchInitialState(
                        recent: recent,
                        topTags: topTags,
                        typeCounts: typeCounts,
                        onOpenQuery: (String query, {bool record = true}) {
                          _setFieldText(query);
                          if (record) {
                            controller.openRecent(query);
                          } else {
                            controller.openSuggestion(query);
                          }
                        },
                        onTypeSelected: controller.setTypeFilter,
                        onRemoveRecent: controller.removeRecent,
                        onClearAll: controller.clearRecent,
                      )
                    else
                      results.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (_, _) => const AppErrorView(),
                        data: (List<SavedItem> items) {
                          if (items.isEmpty) {
                            return const EmptyState(
                              icon: AppIcons.search,
                              title: SearchStrings.searchNoResultsTitle,
                              message: SearchStrings.searchNoResultsBody,
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              for (
                                int i = 0;
                                i < items.length;
                                i++
                              ) ...<Widget>[
                                if (i > 0)
                                  const SizedBox(height: AppSpacing.listGap),
                                SearchResultTile(
                                  item: items[i],
                                  onTap: () => _openResult(items[i]),
                                  onMorePressed: (BuildContext anchor) =>
                                      ItemActionMenu.show(
                                        anchor,
                                        item: items[i],
                                        tabIndex: widget.tabIndex,
                                      ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Divider(
                      height: AppSpacing.hairline,
                      thickness: AppSpacing.dividerThickness,
                      color: c.divider,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SearchFilterAccordion(
                      expanded: state.filtersExpanded,
                      onToggle: controller.toggleFilters,
                      collections: collections,
                      draftFilter: state.draftFilter,
                      onTypeSelected: controller.setDraftType,
                      onDateSelected: controller.setDraftDate,
                      onCollectionSelected: controller.setDraftCollection,
                      onClear: controller.clearFilters,
                      onApply: controller.applyFilters,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
