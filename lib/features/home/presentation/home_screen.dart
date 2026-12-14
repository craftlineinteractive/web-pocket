import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/collection_card.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/saved_content_tile.dart';
import '../../../core/widgets/screen_header.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/dummy/library_loader.dart';
import '../../../data/dummy/library_snapshot.dart';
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
  });

  final LibrarySnapshot data;
  final int selectedFilter;
  final ValueChanged<int> onFilterSelected;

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
                // TODO(logic): open the subscription screen (S10).
                onProTap: () {},
              ),
              const SizedBox(height: 14),
              AppSearchField(
                hint: AppStrings.homeSearchHint,
                // TODO(logic): open the search screen (S07).
                onTap: () {},
                // TODO(logic): open the search filters sheet.
                onFilterTap: () {},
              ),
              const SizedBox(height: 14),
              HomeSaveCard(
                // TODO(logic): open Save New Content (S06).
                onSaveTap: () {},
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
                // TODO(logic): switch to the Saved tab (S02).
                onActionTap: () {},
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
              final item = data.previewItems()[index];
              return SavedContentTile(
                item: item,
                // TODO(logic): open Content Details (S05) for this item.
                onTap: () {},
                // TODO(logic): open the item action menu.
                onMoreTap: () {},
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
                // TODO(logic): switch to the Collections tab (S03).
                onActionTap: () {},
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
                    (collection) => CollectionCard(
                      collection: collection,
                      itemCount: data.countInCollection(collection.id),
                      // TODO(logic): open Collection Details (S04).
                      onTap: () {},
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
