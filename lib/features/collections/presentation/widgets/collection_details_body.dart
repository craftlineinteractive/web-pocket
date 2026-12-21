import 'package:material_ui/material_ui.dart';

import '../../../../app/navigation/app_navigator.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/time_label.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/filter_chip_bar.dart';
import '../../../../core/widgets/saved_content_tile.dart';
import '../../../../data/models/collection.dart';
import '../../../../data/models/saved_item.dart';
import 'collection_cover_card.dart';
import 'collection_items_toolbar.dart';

/// S04 scrollable body: cover, search field, type chips, sort toolbar, list
/// and empty states. Kept in its own file to keep the screen under 300 lines.
class CollectionDetailsBody extends StatelessWidget {
  const CollectionDetailsBody({
    super.key,
    required this.collection,
    required this.items,
    required this.totalCount,
    required this.selectedFilter,
    required this.sortLabel,
    required this.isGrid,
    required this.menuItemId,
    required this.onFilterSelected,
    required this.onSortTap,
    required this.onViewModeChanged,
    required this.onMenuOpen,
    required this.onOpenOptions,
    this.tabIndex,
  });

  final Collection collection;
  final List<SavedItem> items;
  final int totalCount;
  final int selectedFilter;
  final String sortLabel;
  final bool isGrid;
  final String? menuItemId;
  final ValueChanged<int> onFilterSelected;
  final VoidCallback onSortTap;
  final ValueChanged<bool> onViewModeChanged;
  final void Function(BuildContext anchor, SavedItem item) onMenuOpen;
  final void Function(Collection collection) onOpenOptions;
  final ValueNotifier<int>? tabIndex;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            0,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              CollectionCoverCard(
                collection: collection,
                itemCount: totalCount,
                onMoreTap: () => onOpenOptions(collection),
                onAddContentTap: () => AppNavigator.openSaveContent(
                  context,
                  preselectedCollectionId: collection.id,
                  tabIndex: tabIndex,
                ),
                // TODO(logic): open the system share sheet for this collection.
                onShareTap: () {},
              ),
              const SizedBox(height: AppSpacing.md),
              AppSearchField(
                hint: CollectionDetailsStrings.collectionDetailsSearchHint,
                onTap: () => AppNavigator.openSearch(
                  context,
                  scopeCollectionId: collection.id,
                  tabIndex: tabIndex,
                ),
                onFilterTap: () => AppNavigator.openSearch(
                  context,
                  scopeCollectionId: collection.id,
                  tabIndex: tabIndex,
                  openFiltersExpanded: true,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilterChipBar(
                selectedIndex: selectedFilter,
                onSelected: onFilterSelected,
              ),
              const SizedBox(height: AppSpacing.sm),
              CollectionItemsToolbar(
                itemCount: items.length,
                isGrid: isGrid,
                sortLabel: sortLabel,
                onViewModeChanged: onViewModeChanged,
                onSortTap: onSortTap,
              ),
              const SizedBox(height: AppSpacing.sm),
            ]),
          ),
        ),
        if (items.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.lg,
            ),
            sliver: SliverToBoxAdapter(
              child: totalCount == 0
                  ? EmptyState(
                      icon: AppIcons.folderOff,
                      title:
                          CollectionDetailsStrings.collectionDetailsEmptyTitle,
                      message:
                          CollectionDetailsStrings.collectionDetailsEmptyBody,
                      actionLabel:
                          CollectionDetailsStrings.collectionDetailsAddContent,
                      onActionTap: () => AppNavigator.openSaveContent(
                        context,
                        preselectedCollectionId: collection.id,
                        tabIndex: tabIndex,
                      ),
                    )
                  : const EmptyState(
                      icon: AppIcons.folderOff,
                      title: CollectionDetailsStrings
                          .collectionDetailsFilterEmptyTitle,
                      message: CollectionDetailsStrings
                          .collectionDetailsFilterEmptyBody,
                    ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.lg,
            ),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.listGap),
              itemBuilder: (BuildContext context, int index) {
                final SavedItem item = items[index];
                final String meta = item.source != null
                    ? '${item.source}${CollectionDetailsStrings.metaSeparator}'
                          '${formatTimeLabel(item.createdAt)}'
                    : '${SharedStrings.savedPrefix} '
                          '${formatTimeLabel(item.createdAt)}';
                return SavedContentTile(
                  item: item,
                  subtitle: meta,
                  badgeAboveTitle: true,
                  showThumbnailBadge: false,
                  thumbnailSize: AppSpacing.detailThumbnailSize,
                  highlighted: item.id == menuItemId,
                  onTap: () => AppNavigator.openItem(
                    context,
                    item.id,
                    tabIndex: tabIndex,
                  ),
                  onMorePressed: (BuildContext anchor) =>
                      onMenuOpen(anchor, item),
                );
              },
            ),
          ),
      ],
    );
  }
}
