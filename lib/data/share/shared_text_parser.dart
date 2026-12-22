import '../domain/type_detector.dart';
import '../domain/url_normalizer.dart';
import '../models/item_type.dart';

/// Maximum shared text length accepted from another app (20,000 chars).
const int kSharedTextMaxLength = 20000;
const int kSharedTitleMaxLength = 200;
const int kSharedDescriptionMaxLength = 2000;

/// Pure Dart result of parsing shared text for the S06 share-in form.
class ParsedSharedText {
  const ParsedSharedText({
    required this.type,
    required this.title,
    required this.description,
    this.url,
    this.normalizedUrl,
  });

  /// Preselected type: URL items use the existing detector; text without a
  /// URL becomes a note.
  final ItemType type;
  final String title;
  final String description;

  /// First http/https URL in the text (original, not normalized).
  final String? url;

  /// Normalized copy used for duplicate detection only (tracking params
  /// removed). The original [url] is saved and opened.
  final String? normalizedUrl;

  bool get hasUrl => url != null;
}

/// Parses share-in text into S06 form fields. Pure Dart, no platform calls.
///
/// Rules:
/// - The first http/https URL becomes [ParsedSharedText.url]. Trailing
///   punctuation such as `)`, `.` and `,` is removed from the URL.
/// - Link items take the subject (or the first non-empty line of the rest of
///   the text) as title, truncated to 200 chars.
/// - Text without a valid URL becomes a note: title is the first non-empty
///   line, description is the full text, truncated to 2000 chars.
/// - Truncation is silent.
class SharedTextParser {
  const SharedTextParser();

  static final RegExp _urlPattern = RegExp(
    r'''https?://[^\s<>"']+''',
    caseSensitive: false,
  );
  static const String _trailingPunctuation = '.,;:!?)]}>\'"';
  static final RegExp _inlineSpaces = RegExp(r'[ \t]+');
  static final RegExp _lineBreak = RegExp(r'\r?\n');

  ParsedSharedText? parse({required String text, String? subject}) {
    final String capped = text.length > kSharedTextMaxLength
        ? text.substring(0, kSharedTextMaxLength)
        : text;
    final String trimmed = capped.trim();
    if (trimmed.isEmpty) return null;

    final String? subjectLine = _firstNonEmptyLine(_clean(subject ?? ''));
    final RegExpMatch? match = _urlPattern.firstMatch(trimmed);
    if (match != null) {
      final String candidate = _trimTrailingPunctuation(match.group(0)!);
      final String? normalized = normalizeUrl(candidate);
      if (normalized != null) {
        final String rest = _clean(
          '${trimmed.substring(0, match.start)} '
          '${trimmed.substring(match.end)}',
        );
        final List<String> restLines = _lines(rest);
        final String titleLine;
        final String descriptionSource;
        if (subjectLine != null) {
          titleLine = subjectLine;
          descriptionSource = rest;
        } else if (restLines.isNotEmpty) {
          titleLine = restLines.first;
          descriptionSource = restLines.skip(1).join('\n');
        } else {
          titleLine = '';
          descriptionSource = '';
        }
        return ParsedSharedText(
          type: detectItemTypeFromUrl(candidate),
          title: _truncate(titleLine, kSharedTitleMaxLength),
          description: _truncate(
            descriptionSource,
            kSharedDescriptionMaxLength,
          ),
          url: candidate,
          normalizedUrl: normalized,
        );
      }
    }

    final String cleaned = _clean(trimmed);
    return ParsedSharedText(
      type: ItemType.note,
      title: _truncate(
        _firstNonEmptyLine(cleaned) ?? '',
        kSharedTitleMaxLength,
      ),
      description: _truncate(cleaned, kSharedDescriptionMaxLength),
    );
  }

  static String _trimTrailingPunctuation(String raw) {
    int end = raw.length;
    while (end > 0 && _trailingPunctuation.contains(raw[end - 1])) {
      end--;
    }
    return raw.substring(0, end);
  }

  static String _clean(String raw) {
    final List<String> cleaned = <String>[];
    for (final String line in raw.split(_lineBreak)) {
      final String value = line.trim().replaceAll(_inlineSpaces, ' ');
      if (value.isNotEmpty) cleaned.add(value);
    }
    return cleaned.join('\n');
  }

  static List<String> _lines(String text) =>
      text.isEmpty ? const <String>[] : text.split('\n');

  static String? _firstNonEmptyLine(String text) {
    for (final String line in _lines(text)) {
      if (line.isNotEmpty) return line;
    }
    return null;
  }

  static String _truncate(String value, int max) =>
      value.length <= max ? value : value.substring(0, max);
}
