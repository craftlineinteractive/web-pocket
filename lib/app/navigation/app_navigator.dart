import 'package:material_ui/material_ui.dart';

import '../../data/models/collection.dart';
import '../../features/collections/presentation/collection_details_screen.dart';
import '../../features/collections/presentation/create_collection_sheet.dart';
import '../../features/library/presentation/content_details_screen.dart';
import '../../features/pro/presentation/subscription_screen.dart';
import '../../features/save/presentation/save_content_screen.dart';
import '../../features/search/presentation/search_screen.dart';

/// Centralized imperative navigation helpers. No routing package or named
/// routes. Screens receive ids through constructors and read via providers.
abstract final class AppNavigator {
  /// Tab indices matching [AppShell]'s [IndexedStack] order.
  static const int homeTab = 0;
  static const int savedTab = 1;
  static const int collectionsTab = 2;
  static const int settingsTab = 3;

  /// Pushes S04 Collection Details for [collectionId].
  static Future<void> openCollection(
    BuildContext context,
    String collectionId, {
    ValueNotifier<int>? tabIndex,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CollectionDetailsScreen(
          collectionId: collectionId,
          tabIndex: tabIndex,
        ),
      ),
    );
  }

  /// Pushes S05 Content Details for [itemId].
  static Future<void> openItem(
    BuildContext context,
    String itemId, {
    ValueNotifier<int>? tabIndex,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            ContentDetailsScreen(itemId: itemId, tabIndex: tabIndex),
      ),
    );
  }

  /// Pushes S06 Save New Content, optionally with a collection preselected.
  static Future<void> openSaveContent(
    BuildContext context, {
    String? preselectedCollectionId,
    ValueNotifier<int>? tabIndex,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SaveContentScreen(
          preselectedCollectionId: preselectedCollectionId,
          tabIndex: tabIndex,
        ),
      ),
    );
  }

  /// Pushes S06 in edit mode for [itemId] (type is not changeable).
  static Future<void> openEditItem(
    BuildContext context,
    String itemId, {
    ValueNotifier<int>? tabIndex,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SaveContentScreen(itemId: itemId, tabIndex: tabIndex),
      ),
    );
  }

  /// Pushes S07 Search, optionally scoped to a collection or with the filter
  /// accordion already expanded (tune icons on S01-S04).
  static Future<void> openSearch(
    BuildContext context, {
    String? scopeCollectionId,
    ValueNotifier<int>? tabIndex,
    bool openFiltersExpanded = false,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(
          scopeCollectionId: scopeCollectionId,
          tabIndex: tabIndex,
          openFiltersExpanded: openFiltersExpanded,
        ),
      ),
    );
  }

  /// Pushes S10 Subscription / paywall.
  static Future<void> openSubscription(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const SubscriptionScreen()),
    );
  }

  /// Shows S08 as a modal bottom sheet. Pass [collection] for edit mode.
  /// Resolves with the created or updated collection, or `null` on dismiss.
  static Future<Collection?> showCreateCollectionSheet(
    BuildContext context, {
    Collection? collection,
  }) {
    return showModalBottomSheet<Collection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CreateCollectionSheet(collection: collection),
    );
  }

  /// Switches the shell tab and pops any pushed routes back to the shell.
  static void switchTab(
    BuildContext context,
    ValueNotifier<int>? tabIndex,
    int targetIndex,
  ) {
    if (tabIndex == null) return;
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
    tabIndex.value = targetIndex;
  }
}
