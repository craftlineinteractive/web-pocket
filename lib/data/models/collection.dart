/// A user-created collection of saved items. Pure Dart, no code generation.
class Collection {
  const Collection({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.createdAt,
    required this.updatedAt,
    this.colorHex,
    this.description,
  });

  final String id;
  final String name;

  /// One of: folder, auto_stories, star, image, smart_display, work,
  /// collections_bookmark, palette (MOCKUP.md section 8).
  final String iconKey;
  final String? colorHex;
  final String? description;

  /// UTC creation and last-update times.
  final DateTime createdAt;
  final DateTime updatedAt;
}
