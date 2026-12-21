import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webpocket/app/app.dart';
import 'package:webpocket/app/providers/database_provider.dart';
import 'package:webpocket/core/constants/app_icons.dart';
import 'package:webpocket/core/constants/app_strings.dart';
import 'package:webpocket/core/theme/app_theme.dart';
import 'package:webpocket/core/widgets/saved_content_tile.dart';
import 'package:webpocket/core/widgets/tag_chip.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/models/item_type.dart';
import 'package:webpocket/data/seed/debug_seed.dart';
import 'package:webpocket/features/collections/presentation/collection_details_screen.dart';
import 'package:webpocket/features/collections/presentation/collections_screen.dart';
import 'package:webpocket/features/collections/presentation/widgets/collection_grid_card.dart';
import 'package:webpocket/features/home/presentation/home_screen.dart';
import 'package:webpocket/features/library/presentation/saved_screen.dart';
import 'package:webpocket/features/search/presentation/search_screen.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    database = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await seedSampleData(database, now: DateTime.now());
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    bool app = false,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: app
            ? const WebPocketApp()
            : MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                home: screen,
              ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'S07 debounces typing and renders SQL results in relevance order',
    (WidgetTester tester) async {
      await pumpScreen(tester, const Scaffold(body: SearchScreen()));

      expect(find.text(SearchStrings.searchEmptyPromptTitle), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'design');
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(SearchStrings.searchEmptyPromptTitle), findsOneWidget);
      expect(find.text('Useful Design Resources'), findsNothing);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Useful Design Resources'), findsOneWidget);
      // Title match (Useful Design Resources) sorts before a tag-only match.
      expect(find.text('Minimal Workspace Inspiration'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Useful Design Resources')).dy,
        lessThan(
          tester.getTopLeft(find.text('Minimal Workspace Inspiration')).dy,
        ),
      );

      // Every term must match (AND).
      await tester.enterText(find.byType(TextField), 'design system');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Color Tokens & Semantic Palettes'), findsOneWidget);
      expect(find.text('Useful Design Resources'), findsNothing);

      await tester.enterText(find.byType(TextField), 'design zzzznotfound');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text(SearchStrings.searchNoResultsTitle), findsOneWidget);
    },
  );

  testWidgets('S07 saves history on submit, removes one chip and clears all', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const Scaffold(body: SearchScreen()));

    await tester.enterText(find.byType(TextField), 'design');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Useful Design Resources'), findsOneWidget);

    await tester.tap(find.byTooltip(SharedStrings.clearSearchTooltip));
    await tester.pumpAndSettle();
    expect(find.text(SearchStrings.searchRecentTitle), findsOneWidget);
    expect(find.text('design'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'flutter');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(SharedStrings.clearSearchTooltip));
    await tester.pumpAndSettle();
    expect(find.text('flutter'), findsOneWidget);
    expect(find.text('design'), findsOneWidget);

    // Remove one recent chip with its close icon.
    final Finder closeButtons = find.descendant(
      of: find.byType(TagChip),
      matching: find.byIcon(AppIcons.close),
    );
    expect(closeButtons, findsNWidgets(2));
    await tester.tap(closeButtons.first);
    await tester.pumpAndSettle();
    expect(closeButtons, findsOneWidget);

    await tester.tap(find.text(SearchStrings.searchClearRecent));
    await tester.pumpAndSettle();
    expect(find.text(SearchStrings.searchRecentTitle), findsNothing);
    expect(find.text(SearchStrings.searchEmptyPromptTitle), findsOneWidget);
  });

  testWidgets(
    'S07 opens from an S01 tune icon with expanded filters and applies '
    'the accordion',
    (WidgetTester tester) async {
      await pumpScreen(tester, const SizedBox.shrink(), app: true);
      await tester.tap(find.byTooltip(SharedStrings.filterTooltip));
      await tester.pumpAndSettle();
      expect(find.text('CONTENT TYPE'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'design');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Useful Design Resources'), findsOneWidget);

      // Accordion "Videos" chip (the chip bar has the same label above it).
      final Finder videosChip = find.text('Videos').last;
      await tester.ensureVisible(videosChip);
      await tester.tap(videosChip);
      await tester.pumpAndSettle();
      final Finder apply = find.text(SearchStrings.searchApplyAction);
      await tester.ensureVisible(apply);
      await tester.tap(apply);
      await tester.pumpAndSettle();

      expect(find.text('Creative UI Design Inspiration'), findsOneWidget);
      expect(find.text('Useful Design Resources'), findsNothing);

      // Clear resets the filter and brings the title match back.
      final Finder clear = find.text(SearchStrings.searchClearAction);
      await tester.ensureVisible(clear);
      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(find.text('Useful Design Resources'), findsOneWidget);
    },
  );

  testWidgets(
    'S07 opened from S04 is scoped by one removable collection chip',
    (WidgetTester tester) async {
      await pumpScreen(
        tester,
        const CollectionDetailsScreen(collectionId: 'col-reading-list'),
      );
      final Finder filters = find.byTooltip(SharedStrings.filterTooltip);
      await tester.ensureVisible(filters);
      await tester.tap(filters);
      await tester.pumpAndSettle();

      expect(find.text('CONTENT TYPE'), findsOneWidget);
      final Finder scopeChip = find.ancestor(
        of: find.text('Reading List'),
        matching: find.byType(TagChip),
      );
      expect(scopeChip, findsOneWidget);

      await tester.enterText(find.byType(TextField), 'design');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(
        find.text('Typography Handbook for Digital Reading'),
        findsOneWidget,
      );
      expect(find.text('Useful Design Resources'), findsNothing);

      final Finder removeChip = find.descendant(
        of: scopeChip,
        matching: find.byIcon(AppIcons.close),
      );
      await tester.tap(removeChip);
      await tester.pumpAndSettle();
      expect(
        find.ancestor(
          of: find.text('Reading List'),
          matching: find.byType(TagChip),
        ),
        findsNothing,
      );
      expect(find.text('Useful Design Resources'), findsOneWidget);
    },
  );

  testWidgets('S01 chips filter the recent list and S02 updates its count', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const Scaffold(body: HomeScreen()));
    expect(find.byType(SavedContentTile), findsNWidgets(3));
    await tester.tap(find.text(SharedStrings.filterLinks));
    await tester.pumpAndSettle();
    final List<SavedContentTile> homeTiles = tester
        .widgetList<SavedContentTile>(find.byType(SavedContentTile))
        .toList(growable: false);
    expect(homeTiles, isNotEmpty);
    expect(
      homeTiles.every(
        (SavedContentTile tile) => tile.item.type == ItemType.website,
      ),
      isTrue,
    );

    await pumpScreen(tester, const Scaffold(body: SavedScreen()));
    await tester.tap(find.text(SharedStrings.filterLinks));
    await tester.pumpAndSettle();
    expect(find.text('5 items'), findsOneWidget);
    final List<SavedContentTile> savedTiles = tester
        .widgetList<SavedContentTile>(find.byType(SavedContentTile))
        .toList(growable: false);
    expect(savedTiles, hasLength(5));
  });

  testWidgets(
    'S07 initial state shows suggestions; a tag suggestion runs without history',
    (WidgetTester tester) async {
      await pumpScreen(tester, const Scaffold(body: SearchScreen()));
      expect(find.text(SearchStrings.searchSuggestionsTitle), findsOneWidget);
      expect(find.text(SearchStrings.searchSuggestionsTags), findsOneWidget);
      expect(find.text(SearchStrings.searchSuggestionsTypes), findsOneWidget);

      final Finder tagSuggestion = find.ancestor(
        of: find.text('#Reading'),
        matching: find.byType(TagChip),
      );
      expect(tagSuggestion, findsWidgets);
      await tester.ensureVisible(tagSuggestion.first);
      await tester.tap(tagSuggestion.first);
      await tester.pumpAndSettle();
      expect(find.text('My Reading Notes'), findsOneWidget);

      await tester.tap(find.byTooltip(SharedStrings.clearSearchTooltip));
      await tester.pumpAndSettle();
      expect(find.text(SearchStrings.searchRecentTitle), findsNothing);
    },
  );

  testWidgets('favoriting from a search result updates the row in place', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const Scaffold(body: SearchScreen()));
    await tester.enterText(
      find.byType(TextField),
      'Learning New Skills Effectively',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Learning New Skills Effectively'), findsWidgets);

    await tester.tap(find.byTooltip(SharedStrings.itemActionsTooltip).first);
    await tester.pumpAndSettle();
    expect(find.text(ItemActionStrings.itemActionAddFavorite), findsOneWidget);
    await tester.tap(find.text(ItemActionStrings.itemActionAddFavorite));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(SharedStrings.itemActionsTooltip).first);
    await tester.pumpAndSettle();
    expect(
      find.text(ItemActionStrings.itemActionRemoveFavorite),
      findsOneWidget,
    );
  });

  testWidgets('S02 sort sheet sorts in SQL and type chips filter the list', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const Scaffold(body: SavedScreen()));
    expect(
      tester
          .widget<SavedContentTile>(find.byType(SavedContentTile).first)
          .item
          .title,
      'Minimal Workspace Inspiration',
    );

    await tester.tap(find.text(SavedStrings.savedSortLabel));
    await tester.pumpAndSettle();
    expect(find.text(SharedStrings.sortSheetTitle), findsOneWidget);
    await tester.tap(find.text(SavedStrings.savedSortTitleAZ));
    await tester.pumpAndSettle();

    expect(find.text(SavedStrings.savedSortTitleAZ), findsOneWidget);
    expect(
      tester
          .widget<SavedContentTile>(find.byType(SavedContentTile).first)
          .item
          .title,
      'A Practical Guide to Offline-First Mobile Architecture',
    );

    await tester.tap(find.text(SharedStrings.filterLinks));
    await tester.pumpAndSettle();
    final List<SavedContentTile> tiles = tester
        .widgetList<SavedContentTile>(find.byType(SavedContentTile))
        .toList(growable: false);
    expect(tiles, isNotEmpty);
    expect(
      tiles.every(
        (SavedContentTile tile) => tile.item.type == ItemType.website,
      ),
      isTrue,
    );
  });

  testWidgets('S03 sort sheet sorts collections and filter icon opens S07', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const Scaffold(body: CollectionsScreen()));

    await tester.tap(find.text(CollectionsStrings.collectionsSortNewest));
    await tester.pumpAndSettle();
    await tester.tap(find.text(CollectionsStrings.collectionsSortNameAZ));
    await tester.pumpAndSettle();

    expect(find.text(CollectionsStrings.collectionsSortNameAZ), findsOneWidget);
    expect(
      tester
          .widget<CollectionGridCard>(find.byType(CollectionGridCard).first)
          .collection
          .name,
      'Design Systems',
    );

    await tester.tap(find.byTooltip(SharedStrings.filterTooltip));
    await tester.pumpAndSettle();
    expect(find.text('CONTENT TYPE'), findsOneWidget);
  });

  testWidgets('S04 type chips filter items while the header keeps the total', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const CollectionDetailsScreen(collectionId: 'col-reading-list'),
    );
    expect(find.text('12 saved items'), findsOneWidget);

    await tester.tap(find.text(SharedStrings.filterArticles));
    await tester.pumpAndSettle();
    expect(find.text('12 saved items'), findsOneWidget);
    final List<SavedContentTile> tiles = tester
        .widgetList<SavedContentTile>(find.byType(SavedContentTile))
        .toList(growable: false);
    expect(tiles, isNotEmpty);
    expect(
      tiles.every(
        (SavedContentTile tile) => tile.item.type == ItemType.article,
      ),
      isTrue,
    );
  });

  testWidgets('S07 result row menu opens the shared item actions', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const Scaffold(body: SearchScreen()));
    await tester.enterText(find.byType(TextField), 'flutter');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    final Finder menu = find.byTooltip(SharedStrings.itemActionsTooltip).first;
    await tester.ensureVisible(menu);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.text(ItemActionStrings.itemActionEdit), findsOneWidget);
    expect(find.text(ItemActionStrings.itemActionDelete), findsOneWidget);
  });
}
