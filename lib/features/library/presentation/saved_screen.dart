import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/sort_labels.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/item_action_menu.dart';
import '../../../core/widgets/saved_content_tile.dart';
import '../../../core/widgets/screen_header.dart';
import '../../../core/widgets/sort_options_sheet.dart';
import '../../../data/models/item_filter.dart';
import '../../../data/models/item_type.dart';
import '../../../data/models/saved_item.dart';
import '../../../data/models/sort_order.dart';
import '../providers/library_providers.dart';
import 'widgets/saved_list_toolbar.dart';

/// S02 - Saved ("Everything you've collected.").
///
/// Reads saved items from the local database through Riverpod. Type chips
/// and the sort sheet filter and sort in SQL. View toggle stays visual-only.
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({this.tabIndex, super.key});

  /// Shell tab notifier passed through to pushed detail screens.
  final ValueNotifier<int>? tabIndex;

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  Future<void> _openSort() async {
    final SavedListState current = ref.read(savedListProvider);
    final ItemSort? selected = await SortOptionsSheet.show<ItemSort>(
      context,
      choices: itemSortChoices,
      selected: current.sort,
    );
    if (selected != null && mounted) {
      ref.read(savedListProvider.notifier).selectSort(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SavedListState listState = ref.watch(savedListProvider);
    final int selectedFilter = listState.filterIndex;
    final Set<ItemType> types = selectedFilter == 0
        ? const <ItemType>{}
        : <ItemType>{kFilterOptions[selectedFilter].type!};
    final AsyncValue<List<SavedItem>> itemsAsync = ref.watch(
      filteredItemsProvider(
        ItemListQuery(
          filter: ItemFilter(types: types),
          sort: listState.sort,
        ),
      ),
    );

    return SafeArea(
      bottom: false,
      child: Builder(
        builder: (BuildContext context) {
          if (itemsAsync.hasError) {
            return const AppErrorView();
          }
          if (!itemsAsync.hasValue) {
            return const AppLoadingView();
          }
          return _SavedBody(
            items: itemsAsync.requireValue,
            selectedFilter: selectedFilter,
            sortLabel: itemSortLabel(listState.sort),
            tabIndex: widget.tabIndex,
            onFilterSelected: ref.read(savedListProvider.notifier).selectFilter,
            onSortTap: _openSort,
          );
        },
      ),
    );
  }
}

class _SavedBody extends StatelessWidget {
  const _SavedBody({
    required this.items,
    required this.selectedFilter,
    required this.sortLabel,
    required this.onFilterSelected,
    required this.onSortTap,
    this.tabIndex,
  });

  final List<SavedItem> items;
  final int selectedFilter;
  final String sortLabel;
  final ValueChanged<int> onFilterSelected;
  final VoidCallback onSortTap;
  final ValueNotifier<int>? tabIndex;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.sm,
            AppSpacing.screenPadding,
            0,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              ScreenHeader(
                title: SavedStrings.savedTitle,
                subtitle: SavedStrings.savedSubtitle,
                onProTap: () => AppNavigator.openSubscription(context),
              ),
              const SizedBox(height: AppSpacing.x14),
              AppSearchField(
                hint: SavedStrings.savedSearchHint,
                onTap: () =>
                    AppNavigator.openSearch(context, tabIndex: tabIndex),
                onFilterTap: () => AppNavigator.openSearch(
                  context,
                  tabIndex: tabIndex,
                  openFiltersExpanded: true,
                ),
              ),
              const SizedBox(height: AppSpacing.x14),
              FilterChipBar(
                selectedIndex: selectedFilter,
                onSelected: onFilterSelected,
              ),
              const SizedBox(height: AppSpacing.sm),
              SavedListToolbar(
                itemCount: items.length,
                sortLabel: sortLabel,
                onSortTap: onSortTap,
                // TODO(logic): switch to the grid layout (not designed yet).
                onViewModeTap: () {},
              ),
            ]),
          ),
        ),
        if (items.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.md,
              AppSpacing.screenPadding,
              AppSpacing.bottomNavClearance,
            ),
            sliver: SliverToBoxAdapter(
              child: selectedFilter == 0
                  ? const EmptyState(
                      icon: AppIcons.bookmarkBorder,
                      title: SavedStrings.savedEmptyTitle,
                      message: SavedStrings.savedEmptyBody,
                    )
                  : const EmptyState(
                      icon: AppIcons.bookmarkBorder,
                      title: SavedStrings.savedFilterEmptyTitle,
                      message: SavedStrings.savedFilterEmptyBody,
                    ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.bottomNavClearance,
            ),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.listGap),
              itemBuilder: (BuildContext context, int index) {
                final SavedItem item = items[index];
                return SavedContentTile(
                  item: item,
                  onTap: () => AppNavigator.openItem(
                    context,
                    item.id,
                    tabIndex: tabIndex,
                  ),
                  onMorePressed: (BuildContext anchor) => ItemActionMenu.show(
                    anchor,
                    item: item,
                    tabIndex: tabIndex,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
