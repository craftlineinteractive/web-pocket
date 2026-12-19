import '../models/tag.dart';

/// Read access to tags. Pure Dart (no Flutter imports).
abstract interface class TagRepository {
  /// All tags in creation order.
  Stream<List<Tag>> watchAll();

  /// Tags attached to one item.
  Stream<List<Tag>> watchForItem(String itemId);
}
