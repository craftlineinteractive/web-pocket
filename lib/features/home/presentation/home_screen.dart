import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/collection_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/item_action_menu.dart';
import '../../../core/widgets/saved_content_tile.dart';
import '../../../core/widgets/screen_header.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/collection_summary.dart';
import '../../../data/models/item_filter.dart';
import '../../../data/models/item_type.dart';
import '../../../data/models/saved_item.dart';
import '../../library/providers/library_providers.dart';
import '../providers/home_providers.dart';
import 'widgets/home_save_card.dart';

/// S01 - Home ("Your Library").
///
/// Reads the three newest items (filtered by the type chip) and the first two
/// collections from the local database through Riverpod providers.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({this.tabIndex, super.key});

  /// Shell tab notifier used by "See All" actions to switch tabs.
  final ValueNotifier<int>? tabIndex;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final int selectedFilter = ref.watch(homeFilterProvider);
    final Set<ItemType> types = selectedFilter == 0
        ? const <ItemType>{}
        : <ItemType>{kFilterOptions[selectedFilter].type!};
    final AsyncValue<List<SavedItem>> recent = ref.watch(
      filteredItemsProvider(
        ItemListQuery(filter: ItemFilter(types: types), limit: 3),
      ),
    );
    final AsyncValue<List<CollectionSummary>> collections = ref.watch(
      homeCollectionsProvider,
    );

    return SafeArea(
      bottom: false,
      child: Builder(
        builder: (BuildContext context) {
          if (recent.hasError || collections.hasError) {
            return const AppErrorView();
          }
          if (!recent.hasValue || !collections.hasValue) {
            return const AppLoadingView();
          }
          return _HomeBody(
            recentItems: recent.requireValue,
            collections: collections.requireValue,
            selectedFilter: selectedFilter,
            onFilterSelected: ref.read(homeFilterProvider.notifier).select,
            tabIndex: widget.tabIndex,
          );
        },
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.recentItems,
    required this.collections,
    required this.selectedFilter,
    required this.onFilterSelected,
    this.tabIndex,
  });

  final List<SavedItem> recentItems;
  final List<CollectionSummary> collections;
  final int selectedFilter;
  final ValueChanged<int> onFilterSelected;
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
                title: HomeStrings.homeTitle,
                subtitle: HomeStrings.homeSubtitle,
                onProTap: () => AppNavigator.openSubscription(context),
              ),
              const SizedBox(height: AppSpacing.x14),
              AppSearchField(
                hint: HomeStrings.homeSearchHint,
                onTap: () =>
                    AppNavigator.openSearch(context, tabIndex: tabIndex),
                onFilterTap: () => AppNavigator.openSearch(
                  context,
                  tabIndex: tabIndex,
                  openFiltersExpanded: true,
                ),
              ),
              const SizedBox(height: AppSpacing.x14),
              HomeSaveCard(
                onSaveTap: () =>
                    AppNavigator.openSaveContent(context, tabIndex: tabIndex),
              ),
              const SizedBox(height: AppSpacing.x14),
              FilterChipBar(
                selectedIndex: selectedFilter,
                onSelected: onFilterSelected,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              SectionHeader(
                title: HomeStrings.homeRecentlySaved,
                actionLabel: HomeStrings.seeAll,
                onActionTap: () => AppNavigator.switchTab(
                  context,
                  tabIndex,
                  AppNavigator.savedTab,
                ),
              ),
            ]),
          ),
        ),
        if (recentItems.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            sliver: SliverToBoxAdapter(
              child: selectedFilter == 0
                  ? EmptyState(
                      icon: AppIcons.bookmarkBorder,
                      title: HomeStrings.homeEmptyRecentTitle,
                      message: HomeStrings.homeEmptyRecentBody,
                      actionLabel: HomeStrings.homeSaveButton,
                      onActionTap: () => AppNavigator.openSaveContent(
                        context,
                        tabIndex: tabIndex,
                      ),
                    )
                  : const EmptyState(
                      icon: AppIcons.bookmarkBorder,
                      title: HomeStrings.homeFilterEmptyTitle,
                      message: HomeStrings.homeFilterEmptyBody,
                    ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              0,
            ),
            sliver: SliverList.separated(
              itemCount: recentItems.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.listGap),
              itemBuilder: (BuildContext context, int index) {
                final SavedItem item = recentItems[index];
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
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.sectionGap,
            AppSpacing.screenPadding,
            0,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              SectionHeader(
                title: HomeStrings.homeMyCollections,
                actionLabel: HomeStrings.seeAll,
                onActionTap: () => AppNavigator.switchTab(
                  context,
                  tabIndex,
                  AppNavigator.collectionsTab,
                ),
              ),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            0,
            AppSpacing.screenPadding,
            AppSpacing.bottomNavClearance,
          ),
          sliver: collections.isEmpty
              ? SliverToBoxAdapter(
                  child: EmptyState(
                    icon: AppIcons.folder,
                    title: HomeStrings.homeEmptyCollectionsTitle,
                    message: HomeStrings.homeEmptyCollectionsBody,
                    actionLabel: CollectionsStrings.collectionsCreateButton,
                    onActionTap: () =>
                        AppNavigator.showCreateCollectionSheet(context),
                  ),
                )
              : SliverLayoutBuilder(
                  builder:
                      (BuildContext context, SliverConstraints constraints) {
                        final List<Widget> cards = collections
                            .map(
                              (CollectionSummary summary) => CollectionCard(
                                collection: summary.collection,
                                itemCount: summary.itemCount,
                                onTap: () => AppNavigator.openCollection(
                                  context,
                                  summary.collection.id,
                                  tabIndex: tabIndex,
                                ),
                              ),
                            )
                            .toList();

                        // Two-column grid built from slivers so it scrolls as one list.
                        return SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent:
                                    (constraints.crossAxisExtent -
                                        AppSpacing.gridGap) /
                                    2,
                                mainAxisSpacing: AppSpacing.gridGap,
                                crossAxisSpacing: AppSpacing.gridGap,
                                mainAxisExtent: 66,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (BuildContext context, int index) => cards[index],
                            childCount: cards.length,
                          ),
                        );
                      },
                ),
        ),
      ],
    );
  }
}
