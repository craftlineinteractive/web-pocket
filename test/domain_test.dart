import 'package:flutter_test/flutter_test.dart';
import 'package:webpocket/data/domain/domain_exceptions.dart';
import 'package:webpocket/data/domain/tag_normalizer.dart';
import 'package:webpocket/data/domain/type_detector.dart';
import 'package:webpocket/data/domain/url_normalizer.dart';
import 'package:webpocket/data/domain/validators.dart';
import 'package:webpocket/data/models/item_type.dart';

Matcher throwsValidation(String field, String reason) {
  return throwsA(
    isA<ValidationException>()
        .having((ValidationException e) => e.field, 'field', field)
        .having((ValidationException e) => e.reason, 'reason', reason),
  );
}

void main() {
  group('normalizeUrl', () {
    test('lowercases scheme and host, strips fragment', () {
      expect(
        normalizeUrl('HTTPS://Example.COM/Path#section'),
        'https://example.com/Path',
      );
    });

    test('strips default ports and keeps non-default ports', () {
      expect(normalizeUrl('http://example.com:80/a'), 'http://example.com/a');
      expect(
        normalizeUrl('https://example.com:443/a'),
        'https://example.com/a',
      );
      expect(
        normalizeUrl('https://example.com:8443/a'),
        'https://example.com:8443/a',
      );
    });

    test('removes a trailing slash on a bare path only', () {
      expect(normalizeUrl('https://example.com/'), 'https://example.com');
      expect(normalizeUrl('https://example.com'), 'https://example.com');
      expect(normalizeUrl('https://example.com/a/'), 'https://example.com/a/');
    });

    test('removes tracking params and keeps others in order', () {
      expect(
        normalizeUrl(
          'https://example.com/post?utm_source=x&id=2&UTM_Medium=y'
          '&fbclid=1&gclid=2&ref=home',
        ),
        'https://example.com/post?id=2&ref=home',
      );
    });

    test('rejects non-http schemes, empty hosts and invalid input', () {
      expect(normalizeUrl(''), isNull);
      expect(normalizeUrl('not a url'), isNull);
      expect(normalizeUrl('ftp://example.com/file'), isNull);
      expect(normalizeUrl('javascript:alert(1)'), isNull);
      expect(normalizeUrl('mailto:user@example.com'), isNull);
      expect(normalizeUrl('https://'), isNull);
    });

    test('isValidWebUrl and hasRejectedScheme', () {
      expect(isValidWebUrl('https://example.com'), isTrue);
      expect(isValidWebUrl('ftp://example.com'), isFalse);
      expect(hasRejectedScheme('javascript:alert(1)'), isTrue);
      expect(hasRejectedScheme('mailto:a@b.c'), isTrue);
      expect(hasRejectedScheme('https://example.com'), isFalse);
      expect(hasRejectedScheme('example.com'), isFalse);
    });
  });

  group('validateUrl', () {
    test('trims and returns a valid URL', () {
      expect(
        validateUrl('  https://example.com/a  ', required: true),
        'https://example.com/a',
      );
    });

    test('required empty url throws required', () {
      expect(
        () => validateUrl('   ', required: true),
        throwsValidation('url', 'required'),
      );
      expect(
        () => validateUrl(null, required: true),
        throwsValidation('url', 'required'),
      );
    });

    test('optional empty url returns null', () {
      expect(validateUrl('', required: false), isNull);
      expect(validateUrl(null, required: false), isNull);
    });

    test('rejects bad schemes, empty host and garbage', () {
      expect(
        () => validateUrl('javascript:alert(1)', required: true),
        throwsValidation('url', 'unsupportedScheme'),
      );
      expect(
        () => validateUrl('ftp://example.com', required: true),
        throwsValidation('url', 'unsupportedScheme'),
      );
      expect(
        () => validateUrl('https://', required: true),
        throwsValidation('url', 'emptyHost'),
      );
      expect(
        () => validateUrl('not a url', required: true),
        throwsValidation('url', 'invalid'),
      );
    });
  });

  group('validateItemTitle', () {
    test('trims and keeps a valid title', () {
      final ResolvedTitle r = validateItemTitle(
        rawTitle: '  Hello  ',
        type: ItemType.article,
        rawUrl: 'https://example.com',
      );
      expect(r.title, 'Hello');
      expect(r.derived, isFalse);
    });

    test('derives empty link title from host without www', () {
      final ResolvedTitle r = validateItemTitle(
        rawTitle: '  ',
        type: ItemType.website,
        rawUrl: 'https://www.Example.com/x',
      );
      expect(r.title, 'example.com');
      expect(r.derived, isTrue);
    });

    test('note and custom require a title', () {
      expect(
        () => validateItemTitle(rawTitle: '', type: ItemType.note),
        throwsValidation('title', 'required'),
      );
      expect(
        () => validateItemTitle(rawTitle: '', type: ItemType.custom),
        throwsValidation('title', 'required'),
      );
    });

    test('rejects titles longer than 200 characters', () {
      expect(
        () => validateItemTitle(rawTitle: 'a' * 201, type: ItemType.note),
        throwsValidation('title', 'tooLong'),
      );
      final ResolvedTitle max = validateItemTitle(
        rawTitle: 'a' * 200,
        type: ItemType.note,
      );
      expect(max.title.length, 200);
    });
  });

  group('validateDescription and collection rules', () {
    test('description trims, allows empty and caps at 2000', () {
      expect(validateDescription('  '), isNull);
      expect(validateDescription(' x '), 'x');
      expect(validateDescription('a' * 2000)!.length, 2000);
      expect(
        () => validateDescription('a' * 2001),
        throwsValidation('description', 'tooLong'),
      );
    });

    test('collection name trims and caps at 40', () {
      expect(validateCollectionName('  Reading  '), 'Reading');
      expect(
        () => validateCollectionName('   '),
        throwsValidation('name', 'required'),
      );
      expect(
        () => validateCollectionName('a' * 41),
        throwsValidation('name', 'tooLong'),
      );
      expect(validateCollectionName('a' * 40).length, 40);
    });

    test('collection description uses the description rules', () {
      expect(validateCollectionDescription(''), isNull);
      expect(
        () => validateCollectionDescription('a' * 2001),
        throwsValidation('description', 'tooLong'),
      );
    });
  });

  group('tag normalization', () {
    test('trims and collapses whitespace', () {
      expect(normalizeTagName('  front   end  '), 'front end');
    });

    test('rejects empty and over 30 characters', () {
      expect(
        () => normalizeTagName('   '),
        throwsValidation('tag', 'required'),
      );
      expect(
        () => normalizeTagName('a' * 31),
        throwsValidation('tag', 'tooLong'),
      );
      expect(normalizeTagName('a' * 30).length, 30);
    });

    test('deduplicates case-insensitively keeping first spelling', () {
      expect(
        validateTagNames(<String>['Design', 'design', ' Reading ', 'DESIGN']),
        <String>['Design', 'Reading'],
      );
    });
  });

  group('detectItemTypeFromUrl', () {
    test('detects video hosts and subdomains', () {
      expect(
        detectItemTypeFromUrl('https://www.youtube.com/watch?v=1'),
        ItemType.video,
      );
      expect(detectItemTypeFromUrl('https://youtu.be/abc'), ItemType.video);
      expect(detectItemTypeFromUrl('https://vimeo.com/1'), ItemType.video);
    });

    test('detects social hosts', () {
      expect(detectItemTypeFromUrl('https://x.com/a'), ItemType.social);
      expect(
        detectItemTypeFromUrl('https://www.instagram.com/p/1'),
        ItemType.social,
      );
      expect(detectItemTypeFromUrl('https://reddit.com/r/a'), ItemType.social);
    });

    test('detects image extensions case-insensitively', () {
      expect(
        detectItemTypeFromUrl('https://example.com/pic.PNG'),
        ItemType.image,
      );
      expect(
        detectItemTypeFromUrl('https://example.com/a.webp?x=1'),
        ItemType.image,
      );
    });

    test('defaults to website for other and invalid input', () {
      expect(detectItemTypeFromUrl('https://example.com/a'), ItemType.website);
      expect(detectItemTypeFromUrl(''), ItemType.website);
      expect(detectItemTypeFromUrl(null), ItemType.website);
      expect(detectItemTypeFromUrl('not a url'), ItemType.website);
      expect(
        detectItemTypeFromUrl('https://notyoutube.com/a'),
        ItemType.website,
      );
    });
  });
}
