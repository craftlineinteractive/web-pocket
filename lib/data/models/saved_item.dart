import 'item_type.dart';

/// A saved item in the library. Immutable, JSON-friendly, no code generation.
///
/// `savedAtLabel` is a preformatted relative string ("2h ago") for the dummy
/// phase only; a real repository will expose a DateTime instead.
class SavedItem {
  const SavedItem({
    required this.id,
    required this.type,
    required this.title,
    required this.savedAtLabel,
    this.url,
    this.source,
    this.description,
    this.tagIds = const <String>[],
    this.collectionId,
    this.isFavorite = false,
    this.thumbnailKey,
    this.savedDateLabel = 'November 28, 2026',
    this.dateAddedLabel = 'Nov 28, 2026 · 14:22',
  });

  final String id;
  final ItemType type;
  final String title;
  final String savedAtLabel;
  final String? url;
  final String? source;
  final String? description;
  final List<String> tagIds;
  final String? collectionId;
  final bool isFavorite;

  /// Local placeholder key; thumbnails are drawn, never fetched (offline-first).
  final String? thumbnailKey;
  final String savedDateLabel;
  final String dateAddedLabel;

  factory SavedItem.fromJson(Map<String, dynamic> json) {
    return SavedItem(
      id: json['id'] as String,
      type: ItemType.fromJson(json['type'] as String?),
      title: json['title'] as String,
      savedAtLabel: json['savedAtLabel'] as String,
      url: json['url'] as String?,
      source: json['source'] as String?,
      description: json['description'] as String?,
      tagIds: (json['tagIds'] as List<dynamic>? ?? <dynamic>[])
          .cast<String>(),
      collectionId: json['collectionId'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
      thumbnailKey: json['thumbnailKey'] as String?,
      savedDateLabel:
          json['savedDateLabel'] as String? ?? 'November 28, 2026',
      dateAddedLabel:
          json['dateAddedLabel'] as String? ?? 'Nov 28, 2026 · 14:22',
    );
  }
}
