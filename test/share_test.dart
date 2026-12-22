import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webpocket/core/constants/app_strings.dart';
import 'package:webpocket/core/utils/plural.dart';
import 'package:webpocket/data/backup/backup_models.dart';
import 'package:webpocket/data/backup/backup_validation.dart';
import 'package:webpocket/data/database/app_database.dart';
import 'package:webpocket/data/domain/domain_exceptions.dart';
import 'package:webpocket/data/domain/validators.dart';
import 'package:webpocket/data/models/item_type.dart';
import 'package:webpocket/data/models/saved_item.dart';
import 'package:webpocket/data/repositories/drift_backup_repository.dart';
import 'package:webpocket/data/share/share_out_text.dart';
import 'package:webpocket/data/share/shared_text_parser.dart';

SavedItem _item({
  String id = 'i1',
  ItemType type = ItemType.website,
  String title = 'Title',
  String? url,
  String? description,
}) {
  return SavedItem(
    id: id,
    type: type,
    title: title,
    url: url,
    description: description,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  group('SharedTextParser', () {
    const SharedTextParser parser = SharedTextParser();

    test('URL only becomes a link with no title or description', () {
      final ParsedSharedText parsed = parser.parse(
        text: 'https://example.com/post',
      )!;
      expect(parsed.type, ItemType.website);
      expect(parsed.url, 'https://example.com/post');
      expect(parsed.normalizedUrl, 'https://example.com/post');
      expect(parsed.title, '');
      expect(parsed.description, '');
      expect(parsed.hasUrl, isTrue);
    });

    test('title line plus URL splits correctly', () {
      final ParsedSharedText parsed = parser.parse(
        text: 'My Shared Title\nhttps://example.com/post',
      )!;
      expect(parsed.type, ItemType.website);
      expect(parsed.title, 'My Shared Title');
      expect(parsed.description, '');
      expect(parsed.url, 'https://example.com/post');
    });

    test('URL in the middle becomes title from the remaining text', () {
      final ParsedSharedText parsed = parser.parse(
        text: 'Look at https://example.com/mid now',
      )!;
      expect(parsed.url, 'https://example.com/mid');
      expect(parsed.title, 'Look at now');
      expect(parsed.description, '');
    });

    test('trailing punctuation is removed from the URL', () {
      final ParsedSharedText parsed = parser.parse(
        text: 'Read https://example.com/post).',
      )!;
      expect(parsed.url, 'https://example.com/post');
      expect(parsed.normalizedUrl, 'https://example.com/post');
      expect(parsed.title, 'Read');
    });

    test('two URLs: only the first is used, the second stays in the text', () {
      final ParsedSharedText parsed = parser.parse(
        text: 'https://first.example/a and https://second.example/b',
      )!;
      expect(parsed.url, 'https://first.example/a');
      expect(parsed.title, contains('second.example'));
      expect(parsed.description, '');
    });

    test('no URL becomes a note with first line title and full text', () {
      final ParsedSharedText parsed = parser.parse(
        text: 'A note title\nSecond line of the note',
      )!;
      expect(parsed.type, ItemType.note);
      expect(parsed.url, isNull);
      expect(parsed.normalizedUrl, isNull);
      expect(parsed.title, 'A note title');
      expect(parsed.description, 'A note title\nSecond line of the note');
    });

    test('subject becomes the title when present', () {
      final ParsedSharedText parsed = parser.parse(
        text: 'https://example.com/only',
        subject: 'Only subject',
      )!;
      expect(parsed.title, 'Only subject');
      expect(parsed.description, '');
      expect(parsed.url, 'https://example.com/only');
    });

    test('subject is ignored for notes without a URL', () {
      final ParsedSharedText parsed = parser.parse(
        text: 'Note line',
        subject: 'Ignored subject',
      )!;
      expect(parsed.type, ItemType.note);
      expect(parsed.title, 'Note line');
      expect(parsed.description, 'Note line');
    });

    test('javascript: text has no URL and becomes a note', () {
      final ParsedSharedText plain = parser.parse(
        text: 'javascript:alert(1)',
      )!;
      expect(plain.type, ItemType.note);
      expect(plain.url, isNull);
      expect(plain.title, 'javascript:alert(1)');
      expect(plain.description, 'javascript:alert(1)');

      final ParsedSharedText mixed = parser.parse(
        text: 'javascript:alert(1) https://example.com/ok',
      )!;
      expect(mixed.url, 'https://example.com/ok');
      expect(mixed.type, ItemType.website);
    });

    test('whitespace-only text is ignored and spaces are cleaned', () {
      expect(parser.parse(text: '   \n\t  '), isNull);
      final ParsedSharedText parsed = parser.parse(
        text: '  Hello    world \n\n  Next line  ',
      )!;
      expect(parsed.title, 'Hello world');
      expect(parsed.description, 'Hello world\nNext line');
    });

    test('text over limits is truncated silently', () {
      final ParsedSharedText longNote = parser.parse(
        text: '${'T' * 250}\n${'d' * 2500}',
      )!;
      expect(longNote.title.length, kSharedTitleMaxLength);
      expect(longNote.description.length, kSharedDescriptionMaxLength);

      final ParsedSharedText longSubject = parser.parse(
        text: 'https://example.com/x',
        subject: 'S' * 300,
      )!;
      expect(longSubject.title.length, kSharedTitleMaxLength);

      final ParsedSharedText longLink = parser.parse(
        text: 'https://example.com/long\nLink title\n${'b' * 25000}',
      )!;
      expect(longLink.url, 'https://example.com/long');
      expect(longLink.title, 'Link title');
      expect(longLink.description.length, kSharedDescriptionMaxLength);

      // A URL after the 20,000 character cap is not parsed.
      final ParsedSharedText capped = parser.parse(
        text: '${'a' * 20005} https://example.com/late',
      )!;
      expect(capped.type, ItemType.note);
      expect(capped.url, isNull);
    });

    test('type detector picks the existing item type', () {
      expect(
        parser.parse(text: 'https://www.youtube.com/watch?v=abc')!.type,
        ItemType.video,
      );
      expect(
        parser.parse(text: 'https://twitter.com/someone/status/1')!.type,
        ItemType.social,
      );
      expect(
        parser.parse(text: 'https://example.com/photo.png')!.type,
        ItemType.image,
      );
      expect(
        parser.parse(text: 'https://example.com/article')!.type,
        ItemType.website,
      );
    });

    test('normalizedUrl strips tracking params but keeps original URL', () {
      final ParsedSharedText parsed = parser.parse(
        text: 'https://example.com/a?utm_source=test&id=1',
      )!;
      expect(parsed.url, 'https://example.com/a?utm_source=test&id=1');
      expect(parsed.normalizedUrl, 'https://example.com/a?id=1');
    });
  });

  group('Share-out text builders', () {
    test('link item shares Title and URL, subject is the title', () {
      final SavedItem item = _item(
        type: ItemType.article,
        title: 'Guide',
        url: 'https://example.com/guide',
        description: 'Ignored for link items',
      );
      expect(buildItemShareText(item), 'Guide\nhttps://example.com/guide');
      expect(buildItemShareSubject(item), 'Guide');
    });

    test('note and custom items share Title and Description', () {
      final SavedItem note = _item(
        type: ItemType.note,
        title: 'Note',
        description: 'Note body',
      );
      expect(buildItemShareText(note), 'Note\nNote body');
      expect(buildItemShareSubject(note), 'Note');

      final SavedItem custom = _item(
        type: ItemType.custom,
        title: 'Custom',
        description: 'Custom body',
      );
      expect(buildItemShareText(custom), 'Custom\nCustom body');
    });

    test('items without a second line share only the title', () {
      expect(
        buildItemShareText(_item(type: ItemType.note, title: 'Just title')),
        'Just title',
      );
      expect(
        buildItemShareText(_item(type: ItemType.website, title: 'No URL')),
        'No URL',
      );
    });

    test('empty collection shares just the name', () {
      expect(buildCollectionShareText('Reading List', <SavedItem>[]), 'Reading List');
    });

    test('one-item collection uses the dash line with URL when present', () {
      final SavedItem link = _item(
        title: 'Guide',
        url: 'https://example.com/guide',
      );
      expect(
        buildCollectionShareText('Reading List', <SavedItem>[link]),
        'Reading List\n- Guide (https://example.com/guide)',
      );
      final SavedItem note = _item(type: ItemType.note, title: 'A note');
      expect(
        buildCollectionShareText('Reading List', <SavedItem>[note]),
        'Reading List\n- A note',
      );
    });

    test('collection truncates after 50 items and adds +N more', () {
      final List<SavedItem> fifty = <SavedItem>[
        for (int i = 0; i < 50; i++)
          _item(title: 'Item $i', url: 'https://example.com/$i'),
      ];
      final List<String> fiftyLines = buildCollectionShareText(
        'Fifty',
        fifty,
      ).split('\n');
      expect(fiftyLines, hasLength(51));
      expect(fiftyLines.last, '- Item 49 (https://example.com/49)');
      expect(fiftyLines.any((String l) => l.endsWith('more')), isFalse);

      final List<SavedItem> fiftyOne = <SavedItem>[
        ...fifty,
        _item(title: 'Extra item', url: 'https://example.com/extra'),
      ];
      final List<String> lines = buildCollectionShareText(
        'Fifty One',
        fiftyOne,
      ).split('\n');
      expect(lines, hasLength(52));
      expect(lines.first, 'Fifty One');
      expect(lines[1], '- Item 0 (https://example.com/0)');
      expect(lines[50], '- Item 49 (https://example.com/49)');
      expect(lines.last, '+1 more');
    });
  });

  group('Plurals', () {
    test('pluralCount returns singular only for 1', () {
      expect(pluralCount(0, 'item', 'items'), '0 items');
      expect(pluralCount(1, 'item', 'items'), '1 item');
      expect(pluralCount(2, 'item', 'items'), '2 items');
    });

    test('uses the shared strings for singular and plural labels', () {
      expect(
        pluralCount(1, SharedStrings.itemsCountSingular, SharedStrings.itemsCountSemantics),
        '1 item',
      );
      expect(
        pluralCount(4, SharedStrings.itemsCountSingular, SharedStrings.itemsCountSemantics),
        '4 items',
      );
    });
  });

  group('Link-requires-URL rule', () {
    test('link types require a URL, note and custom do not', () {
      for (final ItemType type in <ItemType>[
        ItemType.website,
        ItemType.social,
        ItemType.video,
        ItemType.image,
        ItemType.article,
      ]) {
        expect(requiresUrl(type), isTrue, reason: type.name);
      }
      expect(requiresUrl(ItemType.note), isFalse);
      expect(requiresUrl(ItemType.custom), isFalse);
    });

    test('validateUrl requires a URL only when required is true', () {
      expect(() => validateUrl('', required: true), throwsA(isA<ValidationException>()));
      expect(validateUrl('', required: false), isNull);
      expect(
        validateUrl(' https://example.com/x ', required: false),
        'https://example.com/x',
      );
    });

    test('backup validation skips link items without a URL, keeps notes', () {
      Map<String, Object?> raw(String id, String type, String? url) =>
          <String, Object?>{
            'id': id,
            'type': type,
            'title': 'Title $id',
            'url': url,
            'createdAt': '2026-12-01T10:00:00.000Z',
            'updatedAt': '2026-12-01T10:00:00.000Z',
          };
      final String json = jsonEncode(<String, Object?>{
        'format': kBackupFormat,
        'formatVersion': kBackupFormatVersion,
        'schemaVersion': kBackupSchemaVersion,
        'exportedAt': '2026-12-20T09:00:00.000Z',
        'appVersion': '0.1.0',
        'collections': <Object?>[],
        'tags': <Object?>[],
        'items': <Object?>[
          raw('bad-link', 'article', null),
          raw('bad-js', 'website', 'javascript:alert(1)'),
          raw('good-note', 'note', null),
          raw('good-custom', 'custom', null),
        ],
      });
      final ValidatedBackup backup = validateBackupJson(json);
      expect(
        backup.items.map((BackupItem i) => i.id),
        <String>['good-note', 'good-custom'],
      );
      expect(backup.skippedInvalid, 2);
    });
  });

  group('Backup round trip with duplicate URLs', () {
    test('two items with the same URL survive export, wipe and import', () async {
      final AppDatabase db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(db.close);
      final DriftBackupRepository repo = DriftBackupRepository(database: db);
      for (final String id in <String>['dup-1', 'dup-2']) {
        await db
            .into(db.items)
            .insert(
              ItemsCompanion.insert(
                id: id,
                type: 'website',
                title: 'Copy $id',
                url: const Value<String>('https://example.com/same'),
                normalizedUrl: const Value<String>('https://example.com/same'),
                createdAt: 1000,
                updatedAt: 1000,
              ),
            );
      }
      final String json = await repo.exportJson(appVersion: '0.1.0');
      await repo.deleteAllData();
      expect(await db.select(db.items).get(), isEmpty);

      final BackupImportSummary first = await repo.importJson(json);
      expect(first.added, 2);
      expect(first.skippedDuplicates, 0);
      final List<ItemRow> rows = await db.select(db.items).get();
      expect(rows, hasLength(2));
      expect(
        rows.map((ItemRow r) => r.normalizedUrl).toSet(),
        <String>{'https://example.com/same'},
      );

      final BackupImportSummary second = await repo.importJson(json);
      expect(second.added, 0);
      expect(second.skippedDuplicates, 2);
      expect(await db.select(db.items).get(), hasLength(2));
    });
  });
}
