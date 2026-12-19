import 'package:flutter_test/flutter_test.dart';
import 'package:webpocket/core/utils/time_label.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 12, 19, 12, 0, 0);
  String label(Duration ago) => formatTimeLabel(now.subtract(ago), now: now);

  group('formatTimeLabel', () {
    test('just now for future, zero and under one minute', () {
      expect(label(const Duration(seconds: -30)), 'Just now');
      expect(label(Duration.zero), 'Just now');
      expect(label(const Duration(seconds: 59)), 'Just now');
    });

    test('minutes boundaries', () {
      expect(label(const Duration(minutes: 1)), '1 minute ago');
      expect(label(const Duration(minutes: 59)), '59 minutes ago');
      expect(
        formatTimeLabel(now.subtract(const Duration(minutes: 5)), now: now),
        '5 minutes ago',
      );
    });

    test('hours boundaries', () {
      expect(label(const Duration(minutes: 60)), '1 hour ago');
      expect(label(const Duration(hours: 2)), '2 hours ago');
      expect(label(const Duration(hours: 23, minutes: 59)), '23 hours ago');
    });

    test('yesterday boundary', () {
      expect(label(const Duration(hours: 24)), 'Yesterday');
      expect(label(const Duration(hours: 47, minutes: 59)), 'Yesterday');
    });

    test('days boundaries', () {
      expect(label(const Duration(hours: 48)), '2 days ago');
      expect(label(const Duration(days: 3)), '3 days ago');
      expect(label(const Duration(days: 6, hours: 23)), '6 days ago');
    });

    test('weeks boundaries', () {
      expect(label(const Duration(days: 7)), '1 week ago');
      expect(label(const Duration(days: 13)), '1 week ago');
      expect(label(const Duration(days: 14)), '2 weeks ago');
      expect(label(const Duration(days: 27)), '3 weeks ago');
    });

    test('months and years', () {
      expect(label(const Duration(days: 28)), '1 month ago');
      expect(label(const Duration(days: 30)), '1 month ago');
      expect(label(const Duration(days: 59)), '1 month ago');
      expect(label(const Duration(days: 60)), '2 months ago');
      expect(label(const Duration(days: 364)), '12 months ago');
      expect(label(const Duration(days: 365)), '1 year ago');
      expect(label(const Duration(days: 800)), '2 years ago');
    });

    test('accepts local DateTime and compares in UTC', () {
      final DateTime localNow = now.toLocal();
      final DateTime localThen = now
          .subtract(const Duration(hours: 2))
          .toLocal();
      expect(formatTimeLabel(localThen, now: localNow), '2 hours ago');
    });
  });

  group('formatDateLabel', () {
    test('formats long month name, day and year', () {
      expect(
        formatDateLabel(DateTime(2026, 11, 28, 14, 22)),
        'November 28, 2026',
      );
      expect(formatDateLabel(DateTime(2026, 1, 5)), 'January 5, 2026');
    });
  });

  group('formatDateTimeLabel', () {
    test('formats short month, day, year, 24h time and separator', () {
      expect(
        formatDateTimeLabel(DateTime(2026, 11, 28, 14, 22)),
        'Nov 28, 2026 · 14:22',
      );
      expect(
        formatDateTimeLabel(DateTime(2026, 1, 5, 8, 45)),
        'Jan 5, 2026 · 08:45',
      );
    });
  });
}
