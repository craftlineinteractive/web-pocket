/// A user-created collection of saved items.
class Collection {
  const Collection({
    required this.id,
    required this.name,
    required this.iconKey,
    this.description,
    this.updatedAtLabel = 'Recently',
  });

  final String id;
  final String name;

  /// One of: folder, auto_stories, star, image, smart_display, work,
  /// collections_bookmark, palette (MOCKUP.md section 8).
  final String iconKey;
  final String? description;
  final String updatedAtLabel;

  factory Collection.fromJson(Map<String, dynamic> json) {
    return Collection(
      id: json['id'] as String,
      name: json['name'] as String,
      iconKey: json['iconKey'] as String? ?? 'folder',
      description: json['description'] as String?,
      updatedAtLabel: json['updatedAtLabel'] as String? ?? 'Recently',
    );
  }
}
