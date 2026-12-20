import '../models/tag.dart';

/// Read and write access to tags. Pure Dart (no Flutter imports).
abstract interface class TagRepository {
  /// All tags in creation order.
  Stream<List<Tag>> watchAll();

  /// Tags attached to one item.
  Stream<List<Tag>> watchForItem(String itemId);

  /// Validates and returns the tag with [name]. Idempotent: an existing tag
  /// with a case-insensitive match is returned instead of inserting.
  Future<Tag> create(String name);
}
