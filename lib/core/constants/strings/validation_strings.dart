/// INVENTED (C2): validation, duplicate, limit and generic error copy.
abstract final class ValidationStrings {
  static const String titleRequired = 'Title is required.';
  static const String titleTooLong = 'Title must be 200 characters or less.';
  static const String descriptionTooLong =
      'Description must be 2000 characters or less.';
  static const String urlRequired = 'A link is required.';
  static const String urlInvalid = 'Enter a valid http or https link.';
  static const String urlUnsupportedScheme =
      'Only http and https links are allowed.';
  static const String urlEmptyHost = 'Enter a link with a website address.';
  static const String nameRequired = 'Collection name is required.';
  static const String nameTooLong =
      'Collection name must be 40 characters or less.';
  static const String nameDuplicate =
      'A collection with this name already exists.';
  static const String tagRequired = 'Tag name cannot be empty.';
  static const String tagTooLong = 'Tag names must be 30 characters or less.';
  static const String limitReached = 'You have reached the limit.';
  static const String notFound = 'This content no longer exists.';
  static const String generic = 'Something went wrong. Try again.';
}
