import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webpocket/app/app.dart';
import 'package:webpocket/app/app_shell.dart';
import 'package:webpocket/core/theme/app_theme.dart';
import 'package:webpocket/data/dummy/library_loader.dart';
import 'package:webpocket/data/dummy/library_snapshot.dart';
import 'package:webpocket/features/collections/presentation/collection_details_screen.dart';
import 'package:webpocket/features/collections/presentation/collections_screen.dart';
import 'package:webpocket/features/collections/presentation/create_collection_sheet.dart';
import 'package:webpocket/features/library/presentation/content_details_screen.dart';

/// Smoke + B2 screen tests.
///
/// The dummy JSON is loaded once through `runAsync` and primed into the loader,
/// because asset platform-channel replies do not complete in fake async.
void main() {
  Future<void> primeSnapshot(WidgetTester tester) async {
    final LibrarySnapshot? snapshot = await tester.runAsync(() {
      LibraryLoader.reset();
      return LibraryLoader.load();
    });
    LibraryLoader.prime(snapshot!);
  }

  Future<void> pumpApp(WidgetTester tester, {Widget? home}) async {
    await primeSnapshot(tester);
    await tester.pumpWidget(
      home == null
          ? const WebPocketApp()
          : MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: ThemeMode.dark,
              home: home,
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
  }) async {
    await primeSnapshot(tester);
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
        home: Scaffold(body: screen),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(LibraryLoader.reset);

  testWidgets('builds in light and shows the bottom navigation',
      (WidgetTester tester) async {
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

  testWidgets('switching tabs keeps the shell and Home mounted',
      (WidgetTester tester) async {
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

  testWidgets('S03 Collections builds in light and dark',
      (WidgetTester tester) async {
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

  testWidgets('S04 shows the empty state for the empty collection',
      (WidgetTester tester) async {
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

  testWidgets('S08 Create Collection sheet builds in light and dark',
      (WidgetTester tester) async {
    for (final Brightness b in Brightness.values) {
      await pumpScreen(tester, const CreateCollectionSheet(), brightness: b);
      expect(find.text('Collection Name'), findsOneWidget);
      expect(find.text('Choose Collection Icon'), findsOneWidget);
      expect(find.text('Create Collection'), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('S05 Content Details builds in light and dark',
      (WidgetTester tester) async {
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

  testWidgets('creating from S03 opens S08 and Create closes it',
      (WidgetTester tester) async {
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

  testWidgets('no overflow at 360x640 with text scale 1.3',
      (WidgetTester tester) async {
    await primeSnapshot(tester);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
        home: const AppShell(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('B2 screens do not overflow at required sizes and text scales',
      (WidgetTester tester) async {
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
          await pumpScreen(
            tester,
            screen,
            size: size,
            textScale: scale,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'overflow for ${screen.runtimeType} at $size scale $scale',
          );
        }
      }
    }
  });
}
