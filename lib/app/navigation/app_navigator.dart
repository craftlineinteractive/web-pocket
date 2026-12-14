import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../features/placeholders/tab_placeholder_screen.dart';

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
    // TODO(b2-s04): replace placeholder with CollectionDetailsScreen.
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            const TabPlaceholderScreen(title: AppStrings.navCollections),
      ),
    );
  }

  /// Pushes S05 Content Details for [itemId].
  static Future<void> openItem(
    BuildContext context,
    String itemId, {
    ValueNotifier<int>? tabIndex,
  }) {
    // TODO(b2-s05): replace placeholder with ContentDetailsScreen.
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const TabPlaceholderScreen(title: AppStrings.appTitle),
      ),
    );
  }

  /// Shows S08 Create Collection as a modal bottom sheet.
  static Future<void> showCreateCollectionSheet(BuildContext context) {
    // TODO(b2-s08): replace placeholder with CreateCollectionSheet.
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) => const SizedBox(height: 160),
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
