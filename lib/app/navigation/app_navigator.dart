import 'package:material_ui/material_ui.dart';

import '../../features/collections/presentation/collection_details_screen.dart';
import '../../features/collections/presentation/create_collection_sheet.dart';
import '../../features/library/presentation/content_details_screen.dart';

/// Centralized imperative navigation helpers for the UI-only phase.
///
/// Static methods only; screens receive ids through constructors and load data
/// via [LibraryLoader] / [DummyDataSource]. No routing package or named routes.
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
        builder: (_) => ContentDetailsScreen(
          itemId: itemId,
          tabIndex: tabIndex,
        ),
      ),
    );
  }

  /// Shows S08 Create Collection as a modal bottom sheet.
  static Future<void> showCreateCollectionSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const CreateCollectionSheet(),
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
