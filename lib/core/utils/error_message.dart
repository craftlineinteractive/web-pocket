import '../../data/domain/domain_exceptions.dart';
import '../constants/app_strings.dart';

/// Maps domain exceptions to user-facing messages (all copy in
/// app_strings.dart). Unknown errors get the generic message.
String messageForError(Object error) {
  if (error is ValidationException) {
    switch (error.field) {
      case 'title':
        return error.reason == 'tooLong'
            ? ValidationStrings.titleTooLong
            : ValidationStrings.titleRequired;
      case 'description':
        return ValidationStrings.descriptionTooLong;
      case 'url':
        switch (error.reason) {
          case 'required':
            return ValidationStrings.urlRequired;
          case 'unsupportedScheme':
            return ValidationStrings.urlUnsupportedScheme;
          case 'emptyHost':
            return ValidationStrings.urlEmptyHost;
          default:
            return ValidationStrings.urlInvalid;
        }
      case 'name':
        return error.reason == 'tooLong'
            ? ValidationStrings.nameTooLong
            : ValidationStrings.nameRequired;
      case 'tag':
        return error.reason == 'tooLong'
            ? ValidationStrings.tagTooLong
            : ValidationStrings.tagRequired;
    }
  }
  if (error is DuplicateException) return ValidationStrings.nameDuplicate;
  if (error is LimitReachedException) return ValidationStrings.limitReached;
  if (error is NotFoundException) return ValidationStrings.notFound;
  return ValidationStrings.generic;
}
