import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webpocket/app/app.dart';
import 'package:webpocket/app/providers/database_provider.dart';
import 'package:webpocket/core/constants/app_icons.dart';
import 'package:webpocket/core/theme/app_theme.dart';
import 'package:webpocket/core/widgets/collection_picker_sheet.dart';
import 'package:webpocket/core/widgets/confirm_dialog.dart';
import 'package:webpocket/core/widgets/primary_button.dart';
import 'package:webpocket/core/widgets/tag_editor_sheet.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/models/collection.dart';
import 'package:webpocket/data/models/item_type.dart';
import 'package:webpocket/data/seed/debug_seed.dart';
import 'package:webpocket/features/collections/presentation/create_collection_sheet.dart';
import 'package:webpocket/features/collections/presentation/widgets/collection_options_sheet.dart';
import 'package:webpocket/features/library/presentation/content_details_screen.dart';
import 'package:webpocket/features/save/presentation/save_content_screen.dart';
import 'package:webpocket/features/save/presentation/widgets/content_type_picker_sheet.dart';
import 'package:webpocket/features/save/presentation/widgets/save_options_card.dart';

/// Widget tests for C2 write paths: S06 create/edit, S08 create, S05 actions,
/// pickers, tag editor, confirm dialog and overflow of invented components.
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

  Future<void> pumpApp(WidgetTester tester, {AppDatabase? withDatabase}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(withDatabase ?? database),
        ],
        child: const WebPocketApp(),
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

  Future<void> dismissSnackBars(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  Future<void> openSaveForm(WidgetTester tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Save New Content'));
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsOneWidget);
  }

  Future<void> ensureAndTap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('S06 saves a link with collection and tags, lists update live', (
    WidgetTester tester,
  ) async {
    await openSaveForm(tester);
    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'https://example.com/new-guide');
    await tester.enterText(fields.at(1), 'New Guide');
    await tester.enterText(fields.at(2), 'A short description');
    await tester.pumpAndSettle();

    // Detected type badge appears for the link.
    expect(find.text('Website'), findsOneWidget);

    await ensureAndTap(tester, find.text('Select a collection'));
    expect(find.text('Choose a collection'), findsOneWidget);
    await tester.tap(find.text('Reading List').last);
    await tester.pumpAndSettle();
    expect(find.text('Reading List'), findsOneWidget);
    expect(find.text('12 items saved'), findsOneWidget);

    await ensureAndTap(tester, find.text('Add Tag'));
    expect(find.text('Edit tags'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byType(TagEditorSheet),
        matching: find.byType(TextField),
      ),
      'Fresh Tag',
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('#Fresh Tag'), findsOneWidget);

    await ensureAndTap(tester, find.text('Save to Library'));
    expect(find.text('Save Content'), findsNothing);
    expect(find.text('Your Library'), findsOneWidget);
    expect(find.text('New Guide'), findsOneWidget);

    // Database has the new item with collection, tags and normalized URL.
    final ItemRow row = await (database.select(
      database.items,
    )..where((t) => t.title.equals('New Guide'))).getSingle();
    expect(row.type, 'website');
    expect(row.url, 'https://example.com/new-guide');
    expect(row.normalizedUrl, 'https://example.com/new-guide');
    expect(row.collectionId, 'col-reading-list');
    expect(row.description, 'A short description');
    final linked = await (database.select(
      database.itemTags,
    )..where((t) => t.itemId.equals(row.id))).get();
    final tagRows = await database.select(database.tags).get();
    expect(
      linked.map((l) => tagRows.firstWhere((t) => t.id == l.tagId).name),
      contains('Fresh Tag'),
    );

    await dismissSnackBars(tester);
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('New Guide'), findsWidgets);

    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    expect(find.text('13 items'), findsWidgets);
  });

  testWidgets('S06 note requires a title and saves a note unfiled', (
    WidgetTester tester,
  ) async {
    await openSaveForm(tester);

    // Link mode with an empty URL shows the URL error.
    await ensureAndTap(tester, find.text('Save to Library'));
    expect(find.text('A link is required.'), findsOneWidget);
    expect(find.text('Save Content'), findsOneWidget);

    // Switch to Note: the link card hides and the title is required.
    await ensureAndTap(tester, find.text('Note').first);
    expect(find.text('A link is required.'), findsNothing);
    expect(find.text('Content Type'), findsNothing);
    await ensureAndTap(tester, find.text('Save to Library'));
    expect(find.text('Title is required.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Quick note');
    await tester.pumpAndSettle();
    await ensureAndTap(tester, find.text('Save to Library'));
    expect(find.text('Save Content'), findsNothing);

    final ItemRow row = await (database.select(
      database.items,
    )..where((t) => t.title.equals('Quick note'))).getSingle();
    expect(row.type, 'note');
    expect(row.url, isNull);
    expect(row.collectionId, isNull);
    expect(await database.select(database.items).get(), hasLength(31));
  });

  testWidgets('S06 invalid URL shows inline error and writes nothing', (
    WidgetTester tester,
  ) async {
    await openSaveForm(tester);
    await tester.enterText(find.byType(TextField).at(0), 'ftp://example.com');
    await tester.pumpAndSettle();
    await ensureAndTap(tester, find.text('Save to Library'));
    expect(find.text('Only http and https links are allowed.'), findsOneWidget);
    expect(await database.select(database.items).get(), hasLength(30));
  });

  testWidgets('S06 duplicate URL shows a warning and can be saved anyway', (
    WidgetTester tester,
  ) async {
    await openSaveForm(tester);
    final Finder fields = find.byType(TextField);
    // Seeded item-02 URL with tracking params normalizes to the same URL.
    await tester.enterText(
      fields.at(0),
      'https://example.com/personal-finance?utm_source=test',
    );
    await tester.pumpAndSettle();

    await ensureAndTap(tester, find.text('Save to Library'));
    expect(find.text('Already saved'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsOneWidget);
    expect(await database.select(database.items).get(), hasLength(30));

    await ensureAndTap(tester, find.text('Save to Library'));
    await tester.tap(find.text('Save Anyway'));
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsNothing);
    expect(await database.select(database.items).get(), hasLength(31));
  });

  testWidgets('S06 discard guard asks before leaving dirty form', (
    WidgetTester tester,
  ) async {
    await openSaveForm(tester);
    await tester.enterText(find.byType(TextField).at(1), 'Draft title');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsOneWidget);

    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Save Content'), findsNothing);
    expect(await database.select(database.items).get(), hasLength(30));
  });

  testWidgets('rapid double tap on Save creates exactly one row', (
    WidgetTester tester,
  ) async {
    await openSaveForm(tester);
    await tester.enterText(
      find.byType(TextField).at(0),
      'https://example.com/double-tap',
    );
    await tester.pumpAndSettle();

    final Finder save = find.text('Save to Library');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('Save Content'), findsNothing);
    expect(find.text('Your Library'), findsOneWidget);
    final rows =
        await (database.select(database.items)..where(
              (t) => t.normalizedUrl.equals('https://example.com/double-tap'),
            ))
            .get();
    expect(rows, hasLength(1));
    expect(await database.select(database.items).get(), hasLength(31));
  });

  testWidgets('S06 edit mode from S05 prefills and saves changes', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Complete Guide to Personal Finance'));
    await tester.pumpAndSettle();
    expect(find.text('Content Details'), findsOneWidget);

    await ensureAndTap(tester, find.byTooltip('Item actions'));
    await tester.tap(find.text('Edit Details'));
    await tester.pumpAndSettle();
    expect(find.text('Edit details'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('What would you like to save?'), findsNothing);

    await tester.enterText(find.byType(TextField).at(1), 'Edited Title');
    await tester.pumpAndSettle();
    await ensureAndTap(tester, find.text('Save Changes'));

    expect(find.text('Edit details'), findsNothing);
    expect(find.text('Content Details'), findsOneWidget);
    expect(find.text('Edited Title'), findsOneWidget);
    final ItemRow row = await (database.select(
      database.items,
    )..where((t) => t.id.equals('item-02'))).getSingle();
    expect(row.title, 'Edited Title');
    expect(row.collectionId, 'col-reading-list');
  });

  testWidgets('S05 favorite toggles and persists', (WidgetTester tester) async {
    await pumpScreen(tester, const ContentDetailsScreen(itemId: 'item-02'));
    ItemRow row = await (database.select(
      database.items,
    )..where((t) => t.id.equals('item-02'))).getSingle();
    expect(row.isFavorite, isTrue);

    await ensureAndTap(tester, find.byTooltip('Toggle favorite'));
    row = await (database.select(
      database.items,
    )..where((t) => t.id.equals('item-02'))).getSingle();
    expect(row.isFavorite, isFalse);

    await ensureAndTap(tester, find.byTooltip('Toggle favorite'));
    row = await (database.select(
      database.items,
    )..where((t) => t.id.equals('item-02'))).getSingle();
    expect(row.isFavorite, isTrue);
  });

  testWidgets('S05 delete asks for confirmation, pops and removes the row', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Minimal Workspace Inspiration'));
    await tester.pumpAndSettle();

    await ensureAndTap(tester, find.text('Delete'));
    expect(find.text('Delete content?'), findsOneWidget);
    await tester.tap(find.text('Delete Content'));
    await tester.pumpAndSettle();

    expect(find.text('Content Details'), findsNothing);
    expect(find.text('Minimal Workspace Inspiration'), findsNothing);
    expect(find.text('Deleted'), findsOneWidget);
    final rows = await (database.select(
      database.items,
    )..where((t) => t.id.equals('item-01'))).get();
    expect(rows, isEmpty);
    expect(await database.select(database.items).get(), hasLength(29));
  });

  testWidgets('S05 tag editor adds a tag and validates empty input', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const ContentDetailsScreen(itemId: 'item-02'));
    await ensureAndTap(tester, find.text('Edit'));
    expect(find.text('Edit tags'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Tag name cannot be empty.'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byType(TagEditorSheet),
        matching: find.byType(TextField),
      ),
      'Fresh Tag',
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('#Fresh Tag'), findsOneWidget);
    final rows = await (database.select(
      database.itemTags,
    )..where((t) => t.itemId.equals('item-02'))).get();
    expect(rows, hasLength(4));
  });

  testWidgets('S05 collection picker moves the item to unfiled', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const ContentDetailsScreen(itemId: 'item-01'));
    await ensureAndTap(tester, find.text('Inspiration'));
    expect(find.text('Choose a collection'), findsOneWidget);
    expect(find.text('No collection'), findsOneWidget);

    await tester.tap(find.text('No collection'));
    await tester.pumpAndSettle();

    expect(find.text('Unfiled'), findsOneWidget);
    final ItemRow row = await (database.select(
      database.items,
    )..where((t) => t.id.equals('item-01'))).getSingle();
    expect(row.collectionId, isNull);
  });

  testWidgets('item action menu shows only actions valid for the item state', (
    WidgetTester tester,
  ) async {
    // item-02: has URL, collection and is favorite.
    await pumpScreen(tester, const ContentDetailsScreen(itemId: 'item-02'));
    await ensureAndTap(tester, find.byTooltip('Item actions'));
    expect(find.text('Open Content'), findsOneWidget);
    expect(find.text('Edit Details'), findsOneWidget);
    expect(find.text('Remove from Collection'), findsOneWidget);
    expect(find.text('Remove from Favorites'), findsOneWidget);
    expect(find.text('Add to Favorites'), findsNothing);
    expect(find.text('Share'), findsWidgets);
    expect(find.text('Delete Content'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    // item-04: image without URL, filed in a collection, not favorite.
    await pumpScreen(tester, const ContentDetailsScreen(itemId: 'item-04'));
    await ensureAndTap(tester, find.byTooltip('Item actions'));
    expect(find.text('Open Content'), findsNothing);
    expect(find.text('Remove from Collection'), findsOneWidget);
    expect(find.text('Add to Favorites'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    // item-13: URL present, no collection, not favorite.
    await pumpScreen(tester, const ContentDetailsScreen(itemId: 'item-13'));
    await ensureAndTap(tester, find.byTooltip('Item actions'));
    expect(find.text('Open Content'), findsOneWidget);
    expect(find.text('Remove from Collection'), findsNothing);
    expect(find.text('Add to Favorites'), findsOneWidget);
  });

  testWidgets('S08 creates a collection and shows duplicate name inline', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Collection').first);
    await tester.pumpAndSettle();
    expect(find.text('Collection Name'), findsOneWidget);

    // Duplicate name (case-insensitive, trimmed) keeps the sheet open.
    await tester.enterText(
      find
          .descendant(
            of: find.byType(CreateCollectionSheet),
            matching: find.byType(TextField),
          )
          .at(0),
      '  reading list  ',
    );
    final Finder sheet = find.byType(CreateCollectionSheet);
    await ensureAndTap(
      tester,
      find.descendant(
        of: sheet,
        matching: find.widgetWithText(PrimaryButton, 'Create Collection'),
      ),
    );
    expect(
      find.text('A collection with this name already exists.'),
      findsOneWidget,
    );
    expect(find.text('Collection Name'), findsOneWidget);
    expect(await database.select(database.collections).get(), hasLength(8));

    await tester.enterText(
      find
          .descendant(
            of: find.byType(CreateCollectionSheet),
            matching: find.byType(TextField),
          )
          .at(0),
      'Study',
    );
    await tester.pumpAndSettle();
    await ensureAndTap(
      tester,
      find.descendant(
        of: sheet,
        matching: find.widgetWithText(PrimaryButton, 'Create Collection'),
      ),
    );
    expect(find.text('Collection Name'), findsNothing);
    expect(find.text('Collection created'), findsOneWidget);
    expect(find.text('Study'), findsWidgets);
    final rows = await (database.select(
      database.collections,
    )..where((t) => t.name.equals('Study'))).get();
    expect(rows, hasLength(1));
    expect(await database.select(database.collections).get(), hasLength(9));
  });

  testWidgets('rapid double tap on Create Collection creates one row', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Collection').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(CreateCollectionSheet),
            matching: find.byType(TextField),
          )
          .at(0),
      'Study',
    );
    await tester.pumpAndSettle();

    final Finder submit = find.descendant(
      of: find.byType(CreateCollectionSheet),
      matching: find.widgetWithText(PrimaryButton, 'Create Collection'),
    );
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.tap(submit, warnIfMissed: false);
    await tester.pumpAndSettle();

    final rows = await (database.select(
      database.collections,
    )..where((t) => t.name.equals('Study'))).get();
    expect(rows, hasLength(1));
    expect(await database.select(database.collections).get(), hasLength(9));
  });

  testWidgets('deleting a collection from S03 keeps its items unfiled', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More options').first);
    await tester.pumpAndSettle();
    expect(find.text('COLLECTION OPTIONS'), findsOneWidget);
    await tester.tap(find.text('Delete Collection'));
    await tester.pumpAndSettle();
    expect(find.text('Delete collection?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Collection deleted'), findsOneWidget);
    expect(find.text('Reading List'), findsNothing);
    expect(await database.select(database.collections).get(), hasLength(7));
    expect(await database.select(database.items).get(), hasLength(30));
    final stillFiled = await (database.select(
      database.items,
    )..where((t) => t.collectionId.equals('col-reading-list'))).get();
    expect(stillFiled, isEmpty);
  });

  testWidgets('collection edit sheet prefills the collection', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Collection'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Collection'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(CreateCollectionSheet),
        matching: find.text('Reading List'),
      ),
      findsOneWidget,
    );
    await tester.enterText(
      find
          .descendant(
            of: find.byType(CreateCollectionSheet),
            matching: find.byType(TextField),
          )
          .at(0),
      'Reading Queue',
    );
    await tester.pumpAndSettle();
    await ensureAndTap(
      tester,
      find.descendant(
        of: find.byType(CreateCollectionSheet),
        matching: find.widgetWithText(PrimaryButton, 'Save Changes'),
      ),
    );
    expect(find.text('Collection updated'), findsOneWidget);
    final CollectionRow row = await (database.select(
      database.collections,
    )..where((t) => t.id.equals('col-reading-list'))).getSingle();
    expect(row.name, 'Reading Queue');
  });

  testWidgets('C2 invented sheets and dialogs do not overflow', (
    WidgetTester tester,
  ) async {
    const List<Size> sizes = <Size>[
      Size(360, 640),
      Size(412, 915),
      Size(411, 851),
    ];
    final Collection sample = Collection(
      id: 'col-reading-list',
      name: 'Reading List',
      iconKey: 'auto_stories',
      description: 'Long reads and guides worth keeping.',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
    final List<Widget> widgets = <Widget>[
      const SaveContentScreen(itemId: 'item-02'),
      const CollectionPickerSheet(selectedId: 'col-reading-list'),
      const TagEditorSheet(initialTags: <String>['Design', 'Reading']),
      const ContentTypePickerSheet(selected: ItemType.website),
      const ConfirmDialog(
        title: 'Delete content?',
        message: 'This item will be removed from your library.',
        confirmLabel: 'Delete Content',
      ),
      CollectionOptionsSheet(collection: sample),
    ];
    for (final Brightness b in Brightness.values) {
      for (final Size size in sizes) {
        for (final double scale in <double>[1.0, 1.3]) {
          for (final Widget screen in widgets) {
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
  });

  testWidgets('S06 edit mode hides the type selector and keeps 3 fields', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const SaveContentScreen(itemId: 'item-02'));
    expect(find.text('Edit details'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.text('What would you like to save?'), findsNothing);
    expect(find.text('Complete Guide to Personal Finance'), findsOneWidget);
  });

  testWidgets('tag editor shows existing tags as suggestions', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const TagEditorSheet(initialTags: <String>['Design']),
    );
    expect(find.text('Suggestions'), findsOneWidget);
    expect(find.text('+ Reading'), findsOneWidget);
    // Design is already applied, so it is not offered again.
    expect(find.text('+ Design'), findsNothing);
    await tester.tap(find.text('+ Reading'));
    await tester.pumpAndSettle();
    expect(find.text('+ Reading'), findsNothing);
  });

  testWidgets('collection picker offers no collection, existing and create', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const CollectionPickerSheet());
    expect(find.text('Choose a collection'), findsOneWidget);
    expect(find.text('No collection'), findsOneWidget);
    expect(find.text('Reading List'), findsOneWidget);
    expect(find.text('Create Collection'), findsOneWidget);
  });

  testWidgets('empty collections screen shows the Create Collection CTA', (
    WidgetTester tester,
  ) async {
    final AppDatabase empty = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(empty.close);
    await pumpApp(tester, withDatabase: empty);
    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    expect(find.text('No collections yet'), findsOneWidget);
    await tester.tap(find.text('Create Collection').first);
    await tester.pumpAndSettle();
    expect(find.text('Collection Name'), findsOneWidget);
  });

  testWidgets('S06 keeps the form readable at 360x640 scale 1.3', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const SaveContentScreen(),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    expect(find.text('Save Content'), findsOneWidget);
    await tester.ensureVisible(find.text('Save to Library'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Field still reachable and scrollable into view.
    await tester.ensureVisible(find.byType(TextField).at(1));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('S06 description too long shows inline error without saving', (
    WidgetTester tester,
  ) async {
    await openSaveForm(tester);
    await tester.enterText(
      find.byType(TextField).at(0),
      'https://example.com/long',
    );
    await tester.enterText(find.byType(TextField).at(2), 'a' * 2001);
    await tester.pumpAndSettle();
    await ensureAndTap(tester, find.text('Save to Library'));
    expect(
      find.text('Description must be 2000 characters or less.'),
      findsOneWidget,
    );
    expect(await database.select(database.items).get(), hasLength(30));
  });

  testWidgets('item update clears collection, tags and favorite correctly', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const SaveContentScreen(itemId: 'item-01'));
    await tester.enterText(find.byType(TextField).at(1), 'Updated social');
    await tester.pumpAndSettle();
    // Remove both tag chips via the chip remove buttons.
    final Finder removeButtons = find.descendant(
      of: find.byType(SaveOptionsCard),
      matching: find.byIcon(AppIcons.close),
    );
    expect(removeButtons, findsNWidgets(2));
    await ensureAndTap(tester, removeButtons.first);
    await tester.tap(
      find
          .descendant(
            of: find.byType(SaveOptionsCard),
            matching: find.byIcon(AppIcons.close),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await ensureAndTap(tester, find.text('Save Changes'));
    final ItemRow row = await (database.select(
      database.items,
    )..where((t) => t.id.equals('item-01'))).getSingle();
    expect(row.title, 'Updated social');
    final links = await (database.select(
      database.itemTags,
    )..where((t) => t.itemId.equals('item-01'))).get();
    expect(links, isEmpty);
    // Edit form keeps the collection and favorite values untouched.
    expect(row.collectionId, 'col-inspiration');
    expect(row.isFavorite, isTrue);
  });

  testWidgets('updated item timestamp changes but createdAt does not', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const ContentDetailsScreen(itemId: 'item-02'));
    final ItemRow before = await (database.select(
      database.items,
    )..where((t) => t.id.equals('item-02'))).getSingle();
    await database
        .update(database.items)
        .write(const ItemsCompanion(updatedAt: Value<int>(1)));
    await tester.pumpAndSettle();
    await ensureAndTap(tester, find.byTooltip('Toggle favorite'));
    final ItemRow after = await (database.select(
      database.items,
    )..where((t) => t.id.equals('item-02'))).getSingle();
    expect(after.createdAt, before.createdAt);
    expect(after.updatedAt, isNot(1));
  });
}
