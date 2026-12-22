import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webpocket/app/app.dart';
import 'package:webpocket/app/providers/clock_provider.dart';
import 'package:webpocket/app/providers/database_provider.dart';
import 'package:webpocket/app/providers/share_providers.dart';
import 'package:webpocket/app/share/share_in_coordinator.dart';
import 'package:webpocket/core/theme/app_theme.dart';
import 'package:webpocket/core/widgets/item_action_menu_content.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/seed/debug_seed.dart';
import 'package:webpocket/data/share/share_in_gateway.dart';
import 'package:webpocket/data/share/share_out_gateway.dart';
import 'package:webpocket/data/share/shared_text_parser.dart';
import 'package:webpocket/features/collections/presentation/collection_details_screen.dart';
import 'package:webpocket/features/library/presentation/content_details_screen.dart';
import 'package:webpocket/features/save/presentation/save_content_screen.dart';
import 'package:webpocket/features/share/providers/share_in_session.dart';

class _FakeShareInGateway implements ShareInGateway {
  SharedIncomingContent? initial;
  void Function(SharedIncomingContent content)? handler;
  int finishCalls = 0;

  @override
  Future<SharedIncomingContent?> getInitialShare() async => initial;

  @override
  void setOnShareReceived(void Function(SharedIncomingContent content)? onShare) {
    handler = onShare;
  }

  @override
  Future<void> finishShare() async {
    finishCalls++;
  }

  void emit(String text, {String? subject}) =>
      handler?.call(SharedIncomingContent(text: text, subject: subject));
}

class _FakeShareOutGateway implements ShareOutGateway {
  final List<(String, String?)> calls = <(String, String?)>[];
  bool fail = false;

  @override
  Future<void> shareText({required String text, String? subject}) async {
    if (fail) throw StateError('share failed');
    calls.add((text, subject));
  }
}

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

  Future<void> pumpApp(
    WidgetTester tester, {
    required _FakeShareInGateway inGateway,
    _FakeShareOutGateway? outGateway,
    DateTime Function()? clock,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          shareInGatewayProvider.overrideWithValue(inGateway),
          clockProvider.overrideWithValue(
            clock ?? () => DateTime.utc(2026, 1, 1, 12),
          ),
          if (outGateway != null)
            shareOutGatewayProvider.overrideWithValue(outGateway),
        ],
        child: const WebPocketApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    _FakeShareOutGateway? outGateway,
    Brightness brightness = Brightness.light,
    Size? size,
    double textScale = 1.0,
  }) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          if (outGateway != null)
            shareOutGatewayProvider.overrideWithValue(outGateway),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: Scaffold(body: screen),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> ensureAndTap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('share-in opens prefilled S06 from the launch intent', (
    WidgetTester tester,
  ) async {
    final _FakeShareInGateway gateway = _FakeShareInGateway()
      ..initial = const SharedIncomingContent(
        text: 'Shared Title\nhttps://example.com/shared',
      );
    await pumpApp(tester, inGateway: gateway);
    expect(gateway.finishCalls, 0);
    expect(find.text('Save Content'), findsOneWidget);
    expect(find.text('Shared Title'), findsOneWidget);
    expect(find.text('https://example.com/shared'), findsOneWidget);
  });

  testWidgets('saving a share-in item calls finishShare and leaves no route', (
    WidgetTester tester,
  ) async {
    final _FakeShareInGateway gateway = _FakeShareInGateway()
      ..initial = const SharedIncomingContent(
        text: 'Shared Guide\nhttps://example.com/shared-guide',
      );
    await pumpApp(tester, inGateway: gateway);
    expect(find.text('Save Content'), findsOneWidget);

    await ensureAndTap(tester, find.text('Save to Library'));
    expect(gateway.finishCalls, 1);
    expect(find.text('Save Content'), findsNothing);
    expect(find.text('Your Library'), findsOneWidget);
    final ItemRow row = await (database.select(database.items)
          ..where((t) => t.url.equals('https://example.com/shared-guide')))
        .getSingle();
    expect(row.title, 'Shared Guide');
    expect(row.type, 'website');
    expect(row.collectionId, isNull);
    expect(await database.select(database.items).get(), hasLength(31));
  });

  testWidgets('cancelling an untouched share-in calls finishShare', (
    WidgetTester tester,
  ) async {
    final _FakeShareInGateway gateway = _FakeShareInGateway()
      ..initial = const SharedIncomingContent(
        text: 'https://example.com/cancel',
      );
    await pumpApp(tester, inGateway: gateway);
    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsNothing);
    expect(gateway.finishCalls, 1);
    expect(find.text('Save Content'), findsNothing);
    expect(find.text('Your Library'), findsOneWidget);
    expect(await database.select(database.items).get(), hasLength(30));
  });

  testWidgets('edited share-in asks before discarding, then finishShare runs', (
    WidgetTester tester,
  ) async {
    final _FakeShareInGateway gateway = _FakeShareInGateway()
      ..initial = const SharedIncomingContent(
        text: 'https://example.com/edited',
      );
    await pumpApp(tester, inGateway: gateway);
    await tester.enterText(find.byType(TextField).at(1), 'Edited title');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    expect(gateway.finishCalls, 0);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsOneWidget);
    expect(gateway.finishCalls, 0);

    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(gateway.finishCalls, 1);
    expect(find.text('Save Content'), findsNothing);
  });

  testWidgets('share event queued before the navigator exists opens after '
      'flush', (WidgetTester tester) async {
    final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();
    final _FakeShareInGateway gateway = _FakeShareInGateway();
    final List<ShareInSession> opened = <ShareInSession>[];
    final List<int> pushed = <int>[];
    final ShareInCoordinator coordinator = ShareInCoordinator(
      gateway: gateway,
      clock: () => DateTime.utc(2026, 1, 1, 12),
      onOpenSession: opened.add,
      onReplaceSession: (int id, ParsedSharedText content) {},
      onPushSession: (NavigatorState navigator, ShareInSession session) {
        pushed.add(session.id);
        navigator.push<void>(
          MaterialPageRoute<void>(
            builder: (_) => Text('shared-${session.content.url}'),
          ),
        );
      },
      isEdited: () => false,
      activeSessionId: () => opened.isEmpty ? null : opened.last.id,
    );
    addTearDown(coordinator.dispose);
    final Future<void> ready = coordinator.start(
      navigatorKey: key,
      isForeground: () => false,
    );

    coordinator.handleIncoming(
      const SharedIncomingContent(text: 'https://example.com/queued'),
      foreground: false,
    );
    expect(pushed, isEmpty);
    expect(opened, isEmpty);

    await tester.pumpWidget(
      MaterialApp(navigatorKey: key, home: const Scaffold(body: Text('home'))),
    );
    await ready;
    coordinator.flush();
    await tester.pumpAndSettle();
    expect(opened, hasLength(1));
    expect(pushed, hasLength(1));
    expect(opened.single.finishOnClose, isTrue);
    expect(find.text('shared-https://example.com/queued'), findsOneWidget);
  });

  testWidgets('share while another screen is open returns to that screen '
      'without finishShare', (WidgetTester tester) async {
    final _FakeShareInGateway gateway = _FakeShareInGateway();
    await pumpApp(tester, inGateway: gateway);
    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    expect(find.text('Organize everything your way.'), findsOneWidget);

    gateway.emit('https://example.com/over-current');
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsOneWidget);
    expect(find.text('https://example.com/over-current'), findsOneWidget);

    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsNothing);
    expect(find.text('Organize everything your way.'), findsOneWidget);
    expect(gateway.finishCalls, 0);
    expect(await database.select(database.items).get(), hasLength(30));
  });

  testWidgets('duplicate intent is ignored; edited share-in pushes a new S06', (
    WidgetTester tester,
  ) async {
    DateTime now = DateTime.utc(2026, 1, 1, 12);
    final _FakeShareInGateway gateway = _FakeShareInGateway();
    await pumpApp(tester, inGateway: gateway, clock: () => now);

    gateway.emit('https://example.com/first');
    await tester.pumpAndSettle();
    expect(find.text('https://example.com/first'), findsOneWidget);

    // Edit the form so it is no longer untouched.
    await tester.enterText(find.byType(TextField).at(1), 'Mine');
    await tester.pumpAndSettle();

    // Same content within one second is ignored.
    now = now.add(const Duration(milliseconds: 500));
    gateway.emit('https://example.com/first');
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsOneWidget);
    expect(find.text('Mine'), findsOneWidget);
    expect(find.text('https://example.com/first'), findsOneWidget);
    expect(gateway.finishCalls, 0);

    // Different content on an edited form pushes a new S06 on top.
    now = now.add(const Duration(seconds: 2));
    gateway.emit('https://example.com/second');
    await tester.pumpAndSettle();
    expect(find.text('https://example.com/second'), findsOneWidget);
    expect(find.text('https://example.com/first'), findsNothing);
    expect(
      find.byType(SaveContentScreen, skipOffstage: false),
      findsNWidgets(2),
    );

    // The new top S06 is untouched, so back closes it to the edited form.
    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('https://example.com/first'), findsOneWidget);
    expect(find.text('Mine'), findsOneWidget);
    expect(gateway.finishCalls, 0);
  });

  testWidgets('untouched share-in gets content replaced in place', (
    WidgetTester tester,
  ) async {
    DateTime now = DateTime.utc(2026, 1, 1, 12);
    final _FakeShareInGateway gateway = _FakeShareInGateway();
    await pumpApp(tester, inGateway: gateway, clock: () => now);

    gateway.emit('https://example.com/first');
    await tester.pumpAndSettle();
    expect(find.text('https://example.com/first'), findsOneWidget);

    now = now.add(const Duration(seconds: 2));
    gateway.emit('https://example.com/second');
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsOneWidget);
    expect(find.text('https://example.com/second'), findsOneWidget);
    expect(find.text('https://example.com/first'), findsNothing);
    expect(find.byType(SaveContentScreen, skipOffstage: false), findsOneWidget);
  });

  testWidgets('S05 Share calls the share-out gateway with item text', (
    WidgetTester tester,
  ) async {
    final _FakeShareOutGateway out = _FakeShareOutGateway();
    await pumpScreen(
      tester,
      const ContentDetailsScreen(itemId: 'item-02'),
      outGateway: out,
    );
    await ensureAndTap(tester, find.text('Share'));
    expect(out.calls, hasLength(1));
    expect(
      out.calls.single.$1,
      'Complete Guide to Personal Finance\n'
      'https://example.com/personal-finance',
    );
    expect(out.calls.single.$2, 'Complete Guide to Personal Finance');
  });

  testWidgets('item action menu Share shares note title and description', (
    WidgetTester tester,
  ) async {
    final _FakeShareOutGateway out = _FakeShareOutGateway();
    await pumpScreen(
      tester,
      const ContentDetailsScreen(itemId: 'item-06'),
      outGateway: out,
    );
    await ensureAndTap(tester, find.byTooltip('Item actions'));
    await tester.tap(
      find.descendant(
        of: find.byType(ItemActionMenuContent),
        matching: find.text('Share'),
      ),
    );
    await tester.pumpAndSettle();
    expect(out.calls, hasLength(1));
    expect(
      out.calls.single.$1,
      'Ideas for My Next Project\n'
      'A pocket library for everything I save and never re-read.',
    );
    expect(out.calls.single.$2, 'Ideas for My Next Project');
  });

  testWidgets('share failure shows AppFeedback', (WidgetTester tester) async {
    final _FakeShareOutGateway out = _FakeShareOutGateway()..fail = true;
    await pumpScreen(
      tester,
      const ContentDetailsScreen(itemId: 'item-02'),
      outGateway: out,
    );
    await ensureAndTap(tester, find.text('Share'));
    expect(find.text('Could not share.'), findsOneWidget);
  });

  testWidgets('S04 Share shares all collection items with the expected text', (
    WidgetTester tester,
  ) async {
    final _FakeShareOutGateway out = _FakeShareOutGateway();
    await pumpScreen(
      tester,
      const CollectionDetailsScreen(collectionId: 'col-reading-list'),
      outGateway: out,
    );
    await ensureAndTap(tester, find.text('Share'));
    expect(out.calls, hasLength(1));
    final String text = out.calls.single.$1;
    final List<String> lines = text.split('\n');
    expect(lines.first, 'Reading List');
    expect(lines, hasLength(13));
    expect(
      lines,
      contains(
        '- Complete Guide to Personal Finance '
        '(https://example.com/personal-finance)',
      ),
    );
    expect(out.calls.single.$2, 'Reading List');
  });

  testWidgets('S04 Share on an empty collection shows feedback and no sheet', (
    WidgetTester tester,
  ) async {
    final _FakeShareOutGateway out = _FakeShareOutGateway();
    await pumpScreen(
      tester,
      const CollectionDetailsScreen(collectionId: 'col-flutter-notes'),
      outGateway: out,
    );
    await ensureAndTap(tester, find.text('Share'));
    expect(find.text('Nothing to share yet'), findsOneWidget);
    expect(out.calls, isEmpty);
  });

  testWidgets('C5 S06 share-in and share menu do not overflow at required sizes '
      'and scales', (WidgetTester tester) async {
    const List<Size> sizes = <Size>[
      Size(360, 640),
      Size(412, 915),
      Size(411, 851),
    ];
    final ParsedSharedText parsed = const SharedTextParser().parse(
      text:
          'https://example.com/a/very/long/path/for/overflow-checks\n'
          '${'Long description text. ' * 12}',
      subject: 'A shared title used for overflow checks',
    )!;
    final ShareInSession session = ShareInSession(
      id: 1,
      content: parsed,
      finishOnClose: true,
    );

    for (final Brightness b in Brightness.values) {
      for (final Size size in sizes) {
        for (final double scale in <double>[1.0, 1.3]) {
          await pumpScreen(
            tester,
            SaveContentScreen(shareIn: session),
            size: size,
            textScale: scale,
            brightness: b,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'S06 share-in overflow at $size scale $scale ${b.name}',
          );

          await pumpScreen(
            tester,
            const ContentDetailsScreen(itemId: 'item-02'),
            size: size,
            textScale: scale,
            brightness: b,
          );
          final Finder more = find.byTooltip('Item actions');
          await tester.ensureVisible(more);
          await tester.pumpAndSettle();
          await tester.tap(more);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'share menu overflow at $size scale $scale ${b.name}',
          );
          await tester.tapAt(const Offset(5, 5));
          await tester.pumpAndSettle();
        }
      }
    }
  });
}
