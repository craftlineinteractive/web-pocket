import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/collection_card.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/item_action_menu.dart';
import '../../../core/widgets/saved_content_tile.dart';
import '../../../core/widgets/screen_header.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/dummy/library_loader.dart';
import '../../../data/dummy/library_snapshot.dart';
import '../../../data/models/collection.dart';
import '../../../data/models/saved_item.dart';
import 'widgets/home_save_card.dart';

/// S01 - Home ("Your Library").
///
/// Layout is the populated state only; the mockups define no empty, loading or
/// error state for this screen (MOCKUP.md section 6, S01).
class HomeScreen extends StatefulWidget {
  const HomeScreen({this.tabIndex, super.key});

  /// Shell tab notifier used by "See All" actions to switch tabs.
  final ValueNotifier<int>? tabIndex;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<LibrarySnapshot> _future = LibraryLoader.load();

  int _selectedFilter = 0;

  void _onFilterSelected(int index) {
    setState(() => _selectedFilter = index);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: FutureBuilder<LibrarySnapshot>(
        future: _future,
        builder: (BuildContext context, AsyncSnapshot<LibrarySnapshot> snap) {
          final LibrarySnapshot? data = snap.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _HomeBody(
            data: data,
            selectedFilter: _selectedFilter,
            onFilterSelected: _onFilterSelected,
            tabIndex: widget.tabIndex,
          );
        },
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.data,
    required this.selectedFilter,
    required this.onFilterSelected,
    this.tabIndex,
  });

  final LibrarySnapshot data;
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
                title: AppStrings.homeTitle,
                subtitle: AppStrings.homeSubtitle,
                onProTap: () => AppNavigator.openSubscription(context),
              ),
              const SizedBox(height: 14),
              AppSearchField(
                hint: AppStrings.homeSearchHint,
                onTap: () => AppNavigator.openSearch(
                  context,
                  tabIndex: tabIndex,
                ),
                // TODO(logic): open the search filters sheet.
                onFilterTap: () {},
              ),
              const SizedBox(height: 14),
              HomeSaveCard(
                onSaveTap: () => AppNavigator.openSaveContent(
                  context,
                  tabIndex: tabIndex,
                ),
              ),
              const SizedBox(height: 14),
              FilterChipBar(
                selectedIndex: selectedFilter,
                onSelected: onFilterSelected,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              SectionHeader(
                title: AppStrings.homeRecentlySaved,
                actionLabel: AppStrings.seeAll,
                onActionTap: () => AppNavigator.switchTab(
                  context,
                  tabIndex,
                  AppNavigator.savedTab,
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
            0,
          ),
          sliver: SliverList.separated(
            itemCount: data.previewItems().length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.listGap),
            itemBuilder: (BuildContext context, int index) {
              final SavedItem item = data.previewItems()[index];
              return SavedContentTile(
                item: item,
                onTap: () => AppNavigator.openItem(
                  context,
                  item.id,
                  tabIndex: tabIndex,
                ),
                onMorePressed: (BuildContext anchor) =>
                    ItemActionMenu.show(
                  anchor,
                  showRemoveFromCollection: false,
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
                title: AppStrings.homeMyCollections,
                actionLabel: AppStrings.seeAll,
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
          sliver: SliverLayoutBuilder(
            builder: (BuildContext context, SliverConstraints constraints) {
              final List<Widget> cards = data
                  .previewCollections()
                  .map(
                    (Collection collection) => CollectionCard(
                      collection: collection,
                      itemCount: data.countInCollection(collection.id),
                      onTap: () => AppNavigator.openCollection(
                        context,
                        collection.id,
                        tabIndex: tabIndex,
                      ),
                    ),
                  )
                  .toList();

              // Two-column grid built from slivers so it scrolls as one list.
              return SliverGrid(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent:
                      (constraints.crossAxisExtent - AppSpacing.gridGap) / 2,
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
