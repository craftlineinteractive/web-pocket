import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/collection_card.dart';
import '../../../core/widgets/screen_header.dart';
import '../../../data/dummy/library_loader.dart';
import '../../../data/dummy/library_snapshot.dart';
import '../../../data/models/collection.dart';
import 'widgets/collection_grid_card.dart';
import 'widgets/collection_stats_strip.dart';
import 'widgets/collections_section_controls.dart';

/// S03 - Collections ("Organize everything your way.").
///
/// Replaces the Collections tab placeholder. Uses a unified Light+Dark layout
/// (see Light/Dark conflict table in `docs/BUILD_LOG.md`) with derived folder
/// and item counts, visual-only grid/list toggle, and Create Collection sheet.
class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({this.tabIndex, super.key});

  final ValueNotifier<int>? tabIndex;

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  late final Future<LibrarySnapshot> _future = LibraryLoader.load();
  bool _isGrid = true;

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
          return _CollectionsBody(
            data: data,
            isGrid: _isGrid,
            tabIndex: widget.tabIndex,
            onViewModeChanged: (bool isGrid) {
              setState(() => _isGrid = isGrid);
            },
          );
        },
      ),
    );
  }
}

class _CollectionsBody extends StatelessWidget {
  const _CollectionsBody({
    required this.data,
    required this.isGrid,
    required this.onViewModeChanged,
    this.tabIndex,
  });

  final LibrarySnapshot data;
  final bool isGrid;
  final ValueChanged<bool> onViewModeChanged;
  final ValueNotifier<int>? tabIndex;

  @override
  Widget build(BuildContext context) {
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final double cardExtent = textScale > 1.1 ? 236 : 210;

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
                title: AppStrings.collectionsTitle,
                subtitle: AppStrings.collectionsSubtitle,
                onProTap: () => AppNavigator.openSubscription(context),
              ),
              const SizedBox(height: 14),
              AppSearchField(
                hint: AppStrings.collectionsSearchHint,
                radius: AppRadii.lg,
                onTap: () => AppNavigator.openSearch(
                  context,
                  tabIndex: tabIndex,
                ),
                // TODO(logic): open collection filters.
                onFilterTap: () {},
              ),
              const SizedBox(height: 14),
              CollectionStatsStrip(
                collectionCount: data.collections.length,
                itemCount: data.itemCount,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              CollectionsSectionControls(
                collectionCount: data.collections.length,
                isGrid: isGrid,
                onViewModeChanged: onViewModeChanged,
                // TODO(logic): open sort options menu for collections.
                onSortTap: () {},
                onCreateTap: () =>
                    AppNavigator.showCreateCollectionSheet(context),
              ),
              const SizedBox(height: 14),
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
          sliver: isGrid
              ? SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.gridGap,
                    crossAxisSpacing: AppSpacing.gridGap,
                    mainAxisExtent: cardExtent,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {
                      final Collection collection = data.collections[index];
                      return CollectionGridCard(
                        collection: collection,
                        itemCount: data.countInCollection(collection.id),
                        previewItems:
                            data.previewItemsInCollection(collection.id),
                        onTap: () => AppNavigator.openCollection(
                          context,
                          collection.id,
                          tabIndex: tabIndex,
                        ),
                        // TODO(logic): open collection options menu.
                        onMoreTap: () {},
                      );
                    },
                    childCount: data.collections.length,
                  ),
                )
              : SliverList.separated(
                  itemCount: data.collections.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.listGap),
                  itemBuilder: (BuildContext context, int index) {
                    final Collection collection = data.collections[index];
                    return CollectionCard(
                      collection: collection,
                      itemCount: data.countInCollection(collection.id),
                      onTap: () => AppNavigator.openCollection(
                        context,
                        collection.id,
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
