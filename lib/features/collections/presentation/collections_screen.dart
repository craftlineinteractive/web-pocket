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
import '../../../core/widgets/screen_header.dart';
import '../../../data/models/collection_summary.dart';
import '../../../data/models/library_totals.dart';
import '../providers/collections_providers.dart';
import 'widgets/collection_grid_card.dart';
import 'widgets/collection_options_sheet.dart';
import 'widgets/collection_stats_strip.dart';
import 'widgets/collections_section_controls.dart';

/// S03 - Collections ("Organize everything your way.").
///
/// Reads collections and library totals from the database through Riverpod.
/// Counts are derived by SQL. Grid/list toggle is visual-only state.
class CollectionsScreen extends ConsumerStatefulWidget {
  const CollectionsScreen({this.tabIndex, super.key});

  final ValueNotifier<int>? tabIndex;

  @override
  ConsumerState<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends ConsumerState<CollectionsScreen> {
  bool _isGrid = true;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<CollectionSummary>> collectionsAsync = ref.watch(
      collectionsProvider,
    );
    final AsyncValue<LibraryTotals> totalsAsync = ref.watch(
      libraryTotalsProvider,
    );

    return SafeArea(
      bottom: false,
      child: Builder(
        builder: (BuildContext context) {
          if (collectionsAsync.hasError || totalsAsync.hasError) {
            return const AppErrorView();
          }
          if (!collectionsAsync.hasValue || !totalsAsync.hasValue) {
            return const AppLoadingView();
          }
          return _CollectionsBody(
            collections: collectionsAsync.requireValue,
            totals: totalsAsync.requireValue,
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
    required this.collections,
    required this.totals,
    required this.isGrid,
    required this.onViewModeChanged,
    this.tabIndex,
  });

  final List<CollectionSummary> collections;
  final LibraryTotals totals;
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
                title: CollectionsStrings.collectionsTitle,
                subtitle: CollectionsStrings.collectionsSubtitle,
                onProTap: () => AppNavigator.openSubscription(context),
              ),
              const SizedBox(height: AppSpacing.x14),
              AppSearchField(
                hint: CollectionsStrings.collectionsSearchHint,
                radius: AppRadii.lg,
                onTap: () =>
                    AppNavigator.openSearch(context, tabIndex: tabIndex),
                // TODO(logic): open collection filters.
                onFilterTap: () {},
              ),
              const SizedBox(height: AppSpacing.x14),
              CollectionStatsStrip(
                collectionCount: totals.totalCollections,
                itemCount: totals.totalItems,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              CollectionsSectionControls(
                collectionCount: collections.length,
                isGrid: isGrid,
                onViewModeChanged: onViewModeChanged,
                // TODO(logic): open sort options menu for collections.
                onSortTap: () {},
                onCreateTap: () =>
                    AppNavigator.showCreateCollectionSheet(context),
              ),
              const SizedBox(height: AppSpacing.x14),
            ]),
          ),
        ),
        if (collections.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.bottomNavClearance,
            ),
            sliver: SliverToBoxAdapter(
              child: EmptyState(
                icon: AppIcons.folder,
                title: CollectionsStrings.collectionsEmptyTitle,
                message: CollectionsStrings.collectionsEmptyBody,
                actionLabel: CollectionsStrings.collectionsCreateButton,
                onActionTap: () =>
                    AppNavigator.showCreateCollectionSheet(context),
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
            sliver: isGrid
                ? SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.gridGap,
                      crossAxisSpacing: AppSpacing.gridGap,
                      mainAxisExtent: cardExtent,
                    ),
                    delegate: SliverChildBuilderDelegate((
                      BuildContext context,
                      int index,
                    ) {
                      final CollectionSummary summary = collections[index];
                      return CollectionGridCard(
                        collection: summary.collection,
                        itemCount: summary.itemCount,
                        previewTypes: summary.previewTypes,
                        onTap: () => AppNavigator.openCollection(
                          context,
                          summary.collection.id,
                          tabIndex: tabIndex,
                        ),
                        onMoreTap: () => CollectionOptionsSheet.show(
                          context,
                          summary.collection,
                        ),
                      );
                    }, childCount: collections.length),
                  )
                : SliverList.separated(
                    itemCount: collections.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.listGap),
                    itemBuilder: (BuildContext context, int index) {
                      final CollectionSummary summary = collections[index];
                      return CollectionCard(
                        collection: summary.collection,
                        itemCount: summary.itemCount,
                        onTap: () => AppNavigator.openCollection(
                          context,
                          summary.collection.id,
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
