import '../models/item_type.dart';
import 'domain_exceptions.dart';
import 'tag_normalizer.dart';
import 'url_normalizer.dart';

// Pure-Dart domain validation rules (unit tested). Invalid input throws
// [ValidationException] with a field + reason key; the UI maps it to copy.

const int kTitleMaxLength = 200;
const int kDescriptionMaxLength = 2000;
const int kCollectionNameMaxLength = 40;

// Result of validating an item title. [derived] is true when the title was
// empty for a link and came from the URL host.
class ResolvedTitle {
  const ResolvedTitle(this.title, {this.derived = false});

  final String title;
  final bool derived;
}

String? _nullableTrimmed(String? raw) {
  if (raw == null) return null;
  final String value = raw.trim();
  return value.isEmpty ? null : value;
}

// Link-type items require a URL. Notes and custom items may omit it.
bool requiresUrl(ItemType type) =>
    type != ItemType.note && type != ItemType.custom;

// Validates a URL for a link or optional URL field.
//
// Returns the trimmed original URL (the form shown to the user), or `null`
// for an empty optional URL. Link-type items require a URL.
String? validateUrl(String? raw, {required bool required}) {
  final String? value = _nullableTrimmed(raw);
  if (value == null) {
    if (required) throw const ValidationException('url', 'required');
    return null;
  }
  if (isValidWebUrl(value)) return value;
  if (hasRejectedScheme(value)) {
    throw const ValidationException('url', 'unsupportedScheme');
  }
  final Uri? uri = Uri.tryParse(value);
  if (uri != null && uri.hasScheme && uri.host.isEmpty) {
    throw const ValidationException('url', 'emptyHost');
  }
  throw const ValidationException('url', 'invalid');
}

// Validates and resolves a title.
//
// Notes and custom items require 1-200 characters. Link items may have an
// empty title, in which case it is derived from the URL host and marked as
// derived. Titles longer than 200 characters are rejected.
ResolvedTitle validateItemTitle({
  required String? rawTitle,
  required ItemType type,
  String? rawUrl,
}) {
  final String title = (rawTitle ?? '').trim();
  if (title.isEmpty) {
    if (type == ItemType.website ||
        type == ItemType.social ||
        type == ItemType.video ||
        type == ItemType.image ||
        type == ItemType.article) {
      final Uri? uri = Uri.tryParse((rawUrl ?? '').trim());
      final String host = (uri?.host ?? '').toLowerCase();
      if (host.isNotEmpty) {
        final String derived = host.startsWith('www.')
            ? host.substring(4)
            : host;
        return ResolvedTitle(derived, derived: true);
      }
    }
    throw const ValidationException('title', 'required');
  }
  if (title.length > kTitleMaxLength) {
    throw const ValidationException('title', 'tooLong');
  }
  return ResolvedTitle(title);
}

// Validates an optional description (0-2000 characters). Returns the trimmed
// value or `null` when empty.
String? validateDescription(String? raw) {
  final String? value = _nullableTrimmed(raw);
  if (value == null) return null;
  if (value.length > kDescriptionMaxLength) {
    throw const ValidationException('description', 'tooLong');
  }
  return value;
}

// Validates a collection name: trimmed, 1-40 characters.
String validateCollectionName(String? raw) {
  final String value = (raw ?? '').trim();
  if (value.isEmpty) throw const ValidationException('name', 'required');
  if (value.length > kCollectionNameMaxLength) {
    throw const ValidationException('name', 'tooLong');
  }
  return value;
}

// Validates an optional collection description (0-2000 characters).
String? validateCollectionDescription(String? raw) => validateDescription(raw);

// Validates a list of tag names (see [normalizeTagNames]).
List<String> validateTagNames(Iterable<String> raw) => normalizeTagNames(raw);
