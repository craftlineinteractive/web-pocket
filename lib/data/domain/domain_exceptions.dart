/// Domain errors thrown by validators and repositories (pure Dart).
library;

/// A field failed validation. [field] is a stable key ("title", "url",
/// "description", "name", "tag") and [reason] is a stable reason key
/// ("required", "tooLong", "invalid", "unsupportedScheme", "emptyHost").
/// The UI maps both to localized copy in app_strings.dart.
class ValidationException implements Exception {
  const ValidationException(this.field, this.reason);

  final String field;
  final String reason;

  @override
  String toString() => 'ValidationException($field, $reason)';
}

/// A unique value already exists. [existingId] is the row that owns it.
class DuplicateException implements Exception {
  const DuplicateException(this.existingId);

  final String existingId;

  @override
  String toString() => 'DuplicateException($existingId)';
}

/// The LimitPolicy denied an insert. No row was written.
class LimitReachedException implements Exception {
  const LimitReachedException();

  @override
  String toString() => 'LimitReachedException';
}

/// The requested row does not exist.
class NotFoundException implements Exception {
  const NotFoundException(this.id);

  final String id;

  @override
  String toString() => 'NotFoundException($id)';
}
