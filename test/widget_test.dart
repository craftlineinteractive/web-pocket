import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webpocket/app/app.dart';
import 'package:webpocket/app/app_shell.dart';
import 'package:webpocket/app/providers/database_provider.dart';
import 'package:webpocket/core/theme/app_theme.dart';
import 'package:webpocket/core/widgets/async_state_view.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/dummy/library_loader.dart';
import 'package:webpocket/data/dummy/library_snapshot.dart';
import 'package:webpocket/data/seed/debug_seed.dart';
import 'package:webpocket/features/collections/presentation/collection_details_screen.dart';
import 'package:webpocket/features/collections/presentation/collections_screen.dart';
import 'package:webpocket/features/collections/presentation/create_collection_sheet.dart';
import 'package:webpocket/features/home/presentation/home_screen.dart';
import 'package:webpocket/features/library/presentation/content_details_screen.dart';
import 'package:webpocket/features/library/presentation/saved_screen.dart';
import 'package:webpocket/features/pro/presentation/subscription_screen.dart';
import 'package:webpocket/features/save/presentation/save_content_screen.dart';
import 'package:webpocket/features/search/presentation/search_screen.dart';
import 'package:webpocket/features/settings/presentation/settings_screen.dart';

/// Widget tests for all screens.
///
/// S01-S05 read from a seeded in-memory Drift database through a
/// `databaseProvider` override. S06/S07 still use the dummy JSON snapshot,
/// loaded once through `runAsync` and primed into the loader, because asset
/// platform-channel replies do not complete in fake async.
void main() {
  late AppDatabase database;

  setUp(() async {
    LibraryLoader.reset();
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

  Future<void> primeSnapshot(WidgetTester tester) async {
    final LibrarySnapshot? snapshot = await tester.runAsync(() {
      LibraryLoader.reset();
      return LibraryLoader.load();
    });
    LibraryLoader.prime(snapshot!);
  }

  Future<AppDatabase> openEmptyDatabase() async {
    final AppDatabase empty = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(empty.close);
    return empty;
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    Widget? home,
    AppDatabase? withDatabase,
  }) async {
    await primeSnapshot(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(withDatabase ?? database),
        ],
        child: home == null
            ? const WebPocketApp()
            : MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: ThemeMode.dark,
                home: home,
              ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    Brightness brightness = Brightness.light,
    Size? size,
    double textScale = 1.0,
    AppDatabase? withDatabase,
  }) async {
    await primeSnapshot(tester);
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(withDatabase ?? database),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: Scaffold(body: screen),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('builds in light and shows the bottom navigation', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Saved'), findsWidgets);
    expect(find.text('Collections'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Your Library'), findsOneWidget);
  });

  testWidgets('builds in dark theme', (WidgetTester tester) async {
    await pumpApp(tester, home: const AppShell());

    expect(find.text('Home'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Home'))).brightness,
      Brightness.dark,
    );
    expect(find.text('Your Library'), findsOneWidget);
  });

  testWidgets('switching tabs keeps the shell and Home mounted', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Customize your experience.'), findsOneWidget);
    // IndexedStack keeps Home mounted while Settings is shown.
    expect(find.text('Your Library', skipOffstage: false), findsOneWidget);
  });

  testWidgets('Collections tab shows S03', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();

    expect(find.text('Organize everything your way.'), findsOneWidget);
    expect(find.text('My Collections'), findsOneWidget);
    expect(find.text('Create Collection'), findsOneWidget);
  });

  testWidgets('S03 Collections builds in light and dark', (
    WidgetTester tester,
  ) async {
    for (final Brightness b in Brightness.values) {
      await pumpScreen(tester, const CollectionsScreen(), brightness: b);
      expect(find.text('My Collections'), findsOneWidget);
      expect(find.text('Reading List'), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('S04 shows the item list for a populated collection in light and '
      'dark', (WidgetTester tester) async {
    for (final Brightness b in Brightness.values) {
      await pumpScreen(
        tester,
        const CollectionDetailsScreen(collectionId: 'col-reading-list'),
        brightness: b,
      );
      expect(find.text('12 saved items'), findsOneWidget);
      expect(find.text('Collection Items'), findsOneWidget);
      expect(find.text('Complete Guide to Personal Finance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('S04 shows the empty state for the empty collection', (
    WidgetTester tester,
  ) async {
    for (final Brightness b in Brightness.values) {
      await pumpScreen(
        tester,
        const CollectionDetailsScreen(collectionId: 'col-flutter-notes'),
        brightness: b,
      );
      expect(find.text('Flutter Notes'), findsWidgets);
      expect(find.text('Your collection is empty'), findsOneWidget);
      expect(find.text('Add Content'), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('S08 Create Collection sheet builds in light and dark', (
    WidgetTester tester,
  ) async {
    for (final Brightness b in Brightness.values) {
      await pumpScreen(tester, const CreateCollectionSheet(), brightness: b);
      expect(find.text('Collection Name'), findsOneWidget);
      expect(find.text('Choose Collection Icon'), findsOneWidget);
      expect(find.text('Create Collection'), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('S05 Content Details builds in light and dark', (
    WidgetTester tester,
  ) async {
    for (final Brightness b in Brightness.values) {
      await pumpScreen(
        tester,
        const ContentDetailsScreen(itemId: 'item-02'),
        brightness: b,
      );
      expect(find.text('Content Details'), findsOneWidget);
      expect(find.text('Complete Guide to Personal Finance'), findsOneWidget);
      expect(find.text('#Finance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('More Information expands on S05', (WidgetTester tester) async {
    await pumpScreen(tester, const ContentDetailsScreen(itemId: 'item-02'));

    expect(find.text('Original URL'), findsNothing);
    await tester.ensureVisible(find.text('More Information'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More Information'));
    await tester.pumpAndSettle();
    expect(find.text('Original URL'), findsOneWidget);
  });

  testWidgets('tapping a saved row opens S05', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Minimal Workspace Inspiration'));
    await tester.pumpAndSettle();

    expect(find.text('Content Details'), findsOneWidget);
    expect(find.text('ORGANIZATION'), findsOneWidget);
  });

  testWidgets('creating from S03 opens S08 and Create closes it', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Collection'));
    await tester.pumpAndSettle();

    expect(find.text('Collection Name'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Collection Name'), findsNothing);
  });

  testWidgets('no overflow at 360x640 with text scale 1.3', (
    WidgetTester tester,
  ) async {
    await primeSnapshot(tester);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const AppShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('B2 screens do not overflow at required sizes and text scales', (
    WidgetTester tester,
  ) async {
    const List<Size> sizes = <Size>[
      Size(360, 640),
      Size(412, 915),
      Size(411, 851),
    ];
    final List<Widget> screens = <Widget>[
      const CollectionsScreen(),
      const CollectionDetailsScreen(collectionId: 'col-reading-list'),
      const CollectionDetailsScreen(collectionId: 'col-flutter-notes'),
      const ContentDetailsScreen(itemId: 'item-02'),
      const ContentDetailsScreen(itemId: 'item-29'),
      const CreateCollectionSheet(),
    ];

    for (final Size size in sizes) {
      for (final double scale in <double>[1.0, 1.3]) {
        for (final Widget screen in screens) {
          await pumpScreen(tester, screen, size: size, textScale: scale);
          expect(
            tester.takeException(),
            isNull,
            reason: 'overflow for ${screen.runtimeType} at $size scale $scale',
          );
        }
      }
    }
  });

  testWidgets('B3 screens build in light and dark', (
    WidgetTester tester,
  ) async {
    final List<(Widget, String)> screens = <(Widget, String)>[
      (const SaveContentScreen(), 'Save Content'),
      (const SearchScreen(), 'Filter Interaction Reference'),
      (const SettingsScreen(), 'Customize your experience.'),
      (const SubscriptionScreen(), 'Get More From Your Library'),
    ];

    for (final (Widget screen, String marker) in screens) {
      for (final Brightness b in Brightness.values) {
        await pumpScreen(tester, screen, brightness: b);
        expect(find.text(marker), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('S06 opens from S01 and S04 with the collection preselected', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Save New Content'));
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsOneWidget);
    expect(find.text('Select a collection'), findsOneWidget);
    expect(find.text('No collection selected'), findsOneWidget);

    await tester.ensureVisible(find.text('Save to Library'));
    await tester.tap(find.text('Save to Library'));
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsNothing);

    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reading List').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Content').first);
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsOneWidget);
    expect(find.text('Reading List'), findsOneWidget);
    expect(find.text('12 items saved'), findsOneWidget);
  });

  testWidgets('S07 opens from S01, S02 and S03', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Search saved content...'));
    await tester.pumpAndSettle();
    expect(find.text('Filter Interaction Reference'), findsOneWidget);
    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search your saved content...'));
    await tester.pumpAndSettle();
    expect(find.text('Filter Interaction Reference'), findsOneWidget);
    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search collections...'));
    await tester.pumpAndSettle();
    expect(find.text('Filter Interaction Reference'), findsOneWidget);
    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('My Collections'), findsOneWidget);
  });

  testWidgets('every Go Pro chip opens S10 and back returns', (
    WidgetTester tester,
  ) async {
    Future<void> expectProOpensS10() async {
      await tester.tap(find.text('Go Pro').last);
      await tester.pumpAndSettle();
      expect(find.text('Get More From Your Library'), findsOneWidget);
      await tester.tap(find.byTooltip('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('Get More From Your Library'), findsNothing);
    }

    await pumpApp(tester);
    await expectProOpensS10(); // S01

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    await expectProOpensS10(); // S02

    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    await expectProOpensS10(); // S03

    await tester.tap(find.text('Reading List').first);
    await tester.pumpAndSettle();
    await expectProOpensS10(); // S04
    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await expectProOpensS10(); // S09

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Minimal Workspace Inspiration'));
    await tester.pumpAndSettle();
    await expectProOpensS10(); // S05
    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save New Content'));
    await tester.pumpAndSettle();
    await expectProOpensS10(); // S06
  });

  testWidgets('S07 filter accordion expands and S10 plan selection changes', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const SearchScreen());
    expect(find.text('CONTENT TYPE'), findsNothing);
    await tester.ensureVisible(find.text('Filter Interaction Reference'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter Interaction Reference'));
    await tester.pumpAndSettle();
    expect(find.text('CONTENT TYPE'), findsOneWidget);
    await tester.ensureVisible(find.text('Today'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await pumpScreen(tester, const SubscriptionScreen());
    await tester.ensureVisible(find.text('Monthly'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('B3 screens do not overflow at required sizes and text scales', (
    WidgetTester tester,
  ) async {
    const List<Size> sizes = <Size>[
      Size(360, 640),
      Size(412, 915),
      Size(411, 851),
    ];
    final List<Widget> screens = <Widget>[
      const SaveContentScreen(),
      const SearchScreen(),
      const SettingsScreen(),
      const SubscriptionScreen(),
    ];

    for (final Size size in sizes) {
      for (final double scale in <double>[1.0, 1.3]) {
        for (final Widget screen in screens) {
          await pumpScreen(tester, screen, size: size, textScale: scale);
          expect(
            tester.takeException(),
            isNull,
            reason: 'overflow for ${screen.runtimeType} at $size scale $scale',
          );
        }
      }
    }
  });

  testWidgets(
    'B4 all 10 screens do not overflow at required sizes and scales',
    (WidgetTester tester) async {
      const List<Size> sizes = <Size>[
        Size(360, 640),
        Size(412, 915),
        Size(411, 851),
      ];
      final List<Widget> screens = <Widget>[
        const HomeScreen(),
        const SavedScreen(),
        const CollectionsScreen(),
        const CollectionDetailsScreen(collectionId: 'col-reading-list'),
        const CollectionDetailsScreen(collectionId: 'col-flutter-notes'),
        const ContentDetailsScreen(itemId: 'item-02'),
        const ContentDetailsScreen(itemId: 'item-29'),
        const SaveContentScreen(),
        const SearchScreen(),
        const CreateCollectionSheet(),
        const SettingsScreen(),
        const SubscriptionScreen(),
      ];

      for (final Brightness b in Brightness.values) {
        for (final Size size in sizes) {
          for (final double scale in <double>[1.0, 1.3]) {
            for (final Widget screen in screens) {
              await pumpScreen(
                tester,
                screen,
                size: size,
                textScale: scale,
                brightness: b,
              );
              expect(
                tester.takeException(),
                isNull,
                reason:
                    'overflow for ${screen.runtimeType} at $size '
                    'scale $scale ${b.name}',
              );
            }
          }
        }
      }
    },
  );

  testWidgets('S01 shows first-run empty states with an empty database', (
    WidgetTester tester,
  ) async {
    final AppDatabase empty = await openEmptyDatabase();
    await pumpScreen(
      tester,
      const HomeScreen(),
      withDatabase: empty,
      size: const Size(411, 1400),
    );

    expect(find.text('No saved content yet'), findsOneWidget);
    expect(find.text('No collections yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S02 shows the empty state with an empty database', (
    WidgetTester tester,
  ) async {
    final AppDatabase empty = await openEmptyDatabase();
    await pumpScreen(tester, const SavedScreen(), withDatabase: empty);

    expect(find.text('Nothing saved yet'), findsOneWidget);
    expect(find.text('0 items'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S03 shows the empty state with an empty database', (
    WidgetTester tester,
  ) async {
    final AppDatabase empty = await openEmptyDatabase();
    await pumpScreen(tester, const CollectionsScreen(), withDatabase: empty);

    expect(find.text('No collections yet'), findsOneWidget);
    expect(find.text('Create Collection'), findsWidgets);
    expect(find.text('0 Folders'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S04 shows not-found for an unknown collection id', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const CollectionDetailsScreen(collectionId: 'missing-collection'),
    );

    expect(find.text('Collection not found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S05 shows not-found for an unknown item id', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const ContentDetailsScreen(itemId: 'missing'));

    expect(find.text('Content not found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('neutral error view renders the invented error message', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const Scaffold(body: AppErrorView()));

    expect(find.text('Could not load your library.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
