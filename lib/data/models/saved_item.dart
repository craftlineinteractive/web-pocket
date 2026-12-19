import 'item_type.dart';
import 'tag.dart';

/// A saved item in the library. Immutable, pure Dart, no code generation.
///
/// Read models include the resolved [tags] and [collectionName] so list rows
/// need no extra queries. Time labels are formatted at the UI edge.
class SavedItem {
  const SavedItem({
    required this.id,
    required this.type,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.url,
    this.source,
    this.description,
    this.collectionId,
    this.collectionName,
    this.isFavorite = false,
    this.thumbnailKey,
    this.tags = const <Tag>[],
  });

  final String id;
  final ItemType type;
  final String title;
  final String? url;
  final String? source;
  final String? description;
  final String? collectionId;

  /// Name of the collection this item is filed in, from the joined query.
  final String? collectionName;
  final bool isFavorite;

  /// Local placeholder key; thumbnails are drawn, never fetched (offline-first).
  final String? thumbnailKey;

  /// UTC creation and last-update times.
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Tags attached to this item, from the batched tag query.
  final List<Tag> tags;

  List<String> get tagIds =>
      tags.map((Tag tag) => tag.id).toList(growable: false);
}
