import 'domain_exceptions.dart';

// Tag name rules: trimmed, collapsed whitespace, 1-30 characters,
// case-insensitive unique (enforced by the database).

const int kTagNameMaxLength = 30;

// Normalizes a tag name (trim + collapse inner whitespace). Throws
// [ValidationException] when it is empty or longer than 30 characters.
String normalizeTagName(String raw) {
  final String value = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (value.isEmpty) {
    throw const ValidationException('tag', 'required');
  }
  if (value.length > kTagNameMaxLength) {
    throw const ValidationException('tag', 'tooLong');
  }
  return value;
}

// Normalizes a list of tag names and removes case-insensitive duplicates,
// keeping the first spelling.
List<String> normalizeTagNames(Iterable<String> raw) {
  final List<String> out = <String>[];
  final Set<String> seen = <String>{};
  for (final String item in raw) {
    final String name = normalizeTagName(item);
    if (seen.add(name.toLowerCase())) out.add(name);
  }
  return out;
}
