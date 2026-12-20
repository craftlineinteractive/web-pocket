import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/time_label.dart';
import '../../../core/widgets/app_back_header.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/item_action_menu.dart';
import '../../../core/widgets/saved_content_tile.dart';
import '../../../data/models/collection.dart';
import '../../../data/models/saved_item.dart';
import '../providers/collections_providers.dart';
import 'widgets/collection_cover_card.dart';
import 'widgets/collection_items_toolbar.dart';
import 'widgets/collection_options_sheet.dart';

/// S04 - Collection Details ("Reading List").
///
/// Reads one collection and its items from the local database through
/// Riverpod. Shows the designed empty state when the collection has 0 items
/// and the not-found state for a missing id. Filter, sort and grid toggle are
/// visual-only state.
class CollectionDetailsScreen extends ConsumerStatefulWidget {
  const CollectionDetailsScreen({
    required this.collectionId,
    this.tabIndex,
    super.key,
  });

  final String collectionId;
  final ValueNotifier<int>? tabIndex;

  @override
  ConsumerState<CollectionDetailsScreen> createState() =>
      _CollectionDetailsScreenState();
}

class _CollectionDetailsScreenState
    extends ConsumerState<CollectionDetailsScreen> {
  int _selectedFilter = 0;
  bool _isGrid = false;
  String? _menuItemId;

  void _openMenu(BuildContext anchor, SavedItem item) {
    setState(() => _menuItemId = item.id);
    ItemActionMenu.show(
      anchor,
      item: item,
      tabIndex: widget.tabIndex,
    ).whenComplete(() {
      if (mounted) setState(() => _menuItemId = null);
    });
  }

  Future<void> _openCollectionOptions(Collection collection) async {
    final bool? deleted = await CollectionOptionsSheet.show(
      context,
      collection,
    );
    if (deleted == true && mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Collection?> collectionAsync = ref.watch(
      collectionByIdProvider(widget.collectionId),
    );
    final AsyncValue<List<SavedItem>> itemsAsync = ref.watch(
      collectionItemsProvider(widget.collectionId),
    );

    if (collectionAsync.hasError || itemsAsync.hasError) {
      return const Scaffold(body: AppErrorView());
    }
    if (!collectionAsync.hasValue || !itemsAsync.hasValue) {
      return const Scaffold(body: AppLoadingView());
    }

    final Collection? collection = collectionAsync.requireValue;
    if (collection == null) {
      return _NotFound(onProTap: () => AppNavigator.openSubscription(context));
    }
    final List<SavedItem> items = itemsAsync.requireValue;

    return Scaffold(
      body: Column(
        children: <Widget>[
          AppBackHeader(
            title: collection.name,
            subtitle: items.length == 1
                ? '1 ${CollectionDetailsStrings.collectionDetailsSavedItemSingular}'
                : '${items.length} '
                      '${CollectionDetailsStrings.collectionDetailsSavedItemsSuffix}',
            onProTap: () => AppNavigator.openSubscription(context),
          ),
          Expanded(
            child: _CollectionDetailsBody(
              collection: collection,
              items: items,
              selectedFilter: _selectedFilter,
              isGrid: _isGrid,
              menuItemId: _menuItemId,
              tabIndex: widget.tabIndex,
              onFilterSelected: (int i) {
                setState(() => _selectedFilter = i);
              },
              onViewModeChanged: (bool isGrid) {
                setState(() => _isGrid = isGrid);
              },
              onMenuOpen: _openMenu,
              onOpenOptions: _openCollectionOptions,
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: AppNavigator.collectionsTab,
        onSelected: (int index) =>
            AppNavigator.switchTab(context, widget.tabIndex, index),
      ),
    );
  }
}

class _CollectionDetailsBody extends StatelessWidget {
  const _CollectionDetailsBody({
    required this.collection,
    required this.items,
    required this.selectedFilter,
    required this.isGrid,
    required this.menuItemId,
    required this.onFilterSelected,
    required this.onViewModeChanged,
    required this.onMenuOpen,
    required this.onOpenOptions,
    this.tabIndex,
  });

  final Collection collection;
  final List<SavedItem> items;
  final int selectedFilter;
  final bool isGrid;
  final String? menuItemId;
  final ValueChanged<int> onFilterSelected;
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
                itemCount: items.length,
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
                // TODO(logic): open filters for this collection.
                onFilterTap: () {},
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
                onViewModeChanged: onViewModeChanged,
                // TODO(logic): open sort menu for collection items.
                onSortTap: () {},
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
              child: EmptyState(
                icon: AppIcons.folderOff,
                title: CollectionDetailsStrings.collectionDetailsEmptyTitle,
                message: CollectionDetailsStrings.collectionDetailsEmptyBody,
                actionLabel:
                    CollectionDetailsStrings.collectionDetailsAddContent,
                onActionTap: () => AppNavigator.openSaveContent(
                  context,
                  preselectedCollectionId: collection.id,
                  tabIndex: tabIndex,
                ),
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

class _NotFound extends StatelessWidget {
  const _NotFound({required this.onProTap});

  final VoidCallback onProTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          AppBackHeader(
            title: SharedStrings.navCollections,
            onProTap: onProTap,
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  CollectionDetailsStrings.collectionDetailsNotFound,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMd.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
