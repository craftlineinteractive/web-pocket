import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation/app_navigator.dart';
import '../../../app/providers/share_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/sort_labels.dart';
import '../../../core/widgets/app_back_header.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/item_action_menu.dart';
import '../../../core/widgets/sort_options_sheet.dart';
import '../../../data/models/collection.dart';
import '../../../data/models/item_filter.dart';
import '../../../data/models/item_type.dart';
import '../../../data/models/saved_item.dart';
import '../../../data/models/sort_order.dart';
import '../../../data/share/share_out_gateway.dart';
import '../../../data/share/share_out_text.dart';
import '../../library/providers/library_providers.dart';
import '../providers/collections_providers.dart';
import 'widgets/collection_details_body.dart';
import 'widgets/collection_options_sheet.dart';

/// S04 - Collection Details ("Reading List").
///
/// Reads one collection and its items from the local database through
/// Riverpod. Shows the designed empty state when the collection has 0 items
/// and the not-found state for a missing id. Type chips and sort run in SQL;
/// grid toggle is visual-only state. The tune icon opens S07 scoped to this
/// collection with the filter accordion expanded.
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
  bool _isGrid = false;
  String? _menuItemId;

  Future<void> _openSort() async {
    final CollectionListState current = ref.read(collectionListProvider);
    final ItemSort? selected = await SortOptionsSheet.show<ItemSort>(
      context,
      choices: itemSortChoices,
      selected: current.sort,
    );
    if (selected != null && mounted) {
      ref.read(collectionListProvider.notifier).selectSort(selected);
    }
  }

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

  /// Shares the whole collection (all items, not the filtered list). An empty
  /// collection shows feedback and does not open the share sheet.
  Future<void> _shareCollection(
    Collection collection,
    List<SavedItem> allItems,
  ) async {
    if (allItems.isEmpty) {
      AppFeedback.show(context, ShareStrings.shareNothingMessage);
      return;
    }
    final ShareOutGateway gateway = ref.read(shareOutGatewayProvider);
    try {
      await gateway.shareText(
        text: buildCollectionShareText(collection.name, allItems),
        subject: collection.name,
      );
    } catch (_) {
      if (mounted) AppFeedback.show(context, ShareStrings.shareFailedMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Collection?> collectionAsync = ref.watch(
      collectionByIdProvider(widget.collectionId),
    );
    final AsyncValue<List<SavedItem>> itemsAsync = ref.watch(
      collectionItemsProvider(widget.collectionId),
    );
    final CollectionListState listState = ref.watch(collectionListProvider);
    final Set<ItemType> types = listState.filterIndex == 0
        ? const <ItemType>{}
        : <ItemType>{kFilterOptions[listState.filterIndex].type!};
    final AsyncValue<List<SavedItem>> filteredAsync = ref.watch(
      filteredItemsProvider(
        ItemListQuery(
          collectionId: widget.collectionId,
          filter: ItemFilter(types: types),
          sort: listState.sort,
        ),
      ),
    );

    if (collectionAsync.hasError || itemsAsync.hasError) {
      return const Scaffold(body: AppErrorView());
    }
    if (!collectionAsync.hasValue ||
        !itemsAsync.hasValue ||
        !filteredAsync.hasValue) {
      return const Scaffold(body: AppLoadingView());
    }

    final Collection? collection = collectionAsync.requireValue;
    if (collection == null) {
      return _NotFound(onProTap: () => AppNavigator.openSubscription(context));
    }
    final List<SavedItem> allItems = itemsAsync.requireValue;
    final List<SavedItem> items = filteredAsync.requireValue;

    return Scaffold(
      body: Column(
        children: <Widget>[
          AppBackHeader(
            title: collection.name,
            subtitle: allItems.length == 1
                ? '1 ${CollectionDetailsStrings.collectionDetailsSavedItemSingular}'
                : '${allItems.length} '
                      '${CollectionDetailsStrings.collectionDetailsSavedItemsSuffix}',
            onProTap: () => AppNavigator.openSubscription(context),
          ),
          Expanded(
            child: CollectionDetailsBody(
              collection: collection,
              items: items,
              totalCount: allItems.length,
              selectedFilter: listState.filterIndex,
              sortLabel: itemSortLabel(listState.sort),
              isGrid: _isGrid,
              menuItemId: _menuItemId,
              tabIndex: widget.tabIndex,
              onFilterSelected: ref
                  .read(collectionListProvider.notifier)
                  .selectFilter,
              onSortTap: _openSort,
              onViewModeChanged: (bool isGrid) {
                setState(() => _isGrid = isGrid);
              },
              onMenuOpen: _openMenu,
              onOpenOptions: _openCollectionOptions,
              onShareTap: () => _shareCollection(collection, allItems),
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
