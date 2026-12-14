import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webpocket/app/app.dart';
import 'package:webpocket/app/app_shell.dart';
import 'package:webpocket/core/theme/app_theme.dart';
import 'package:webpocket/data/dummy/library_loader.dart';
import 'package:webpocket/data/dummy/library_snapshot.dart';

/// Smoke tests: the app builds in light and dark and shows the bottom nav.
///
/// The dummy JSON is loaded once through `runAsync` and primed into the loader,
/// because asset platform-channel replies do not complete in fake async.
void main() {
  Future<void> pumpApp(WidgetTester tester, {Widget? home}) async {
    final LibrarySnapshot? snapshot =
        await tester.runAsync(() => LibraryLoader.load());
    LibraryLoader.prime(snapshot!);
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

    expect(find.text('Coming soon'), findsOneWidget);
    // IndexedStack keeps Home mounted while Settings is shown.
    expect(find.text('Your Library', skipOffstage: false), findsOneWidget);
  });

  testWidgets('no overflow at 360x640 with text scale 1.3',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final LibrarySnapshot? snapshot =
        await tester.runAsync(() => LibraryLoader.load());
    LibraryLoader.prime(snapshot!);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: const WebPocketApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
