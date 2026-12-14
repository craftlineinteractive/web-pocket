/// The kind of content a saved item holds.
///
/// The seven values match the type labels visible in the mockups
/// (MOCKUP.md 3.1 / section 9 item 11): Website, Social, Video, Image,
/// Article, Note and Custom ("Other" in the filter chips maps to [custom]).
enum ItemType {
  website,
  social,
  video,
  image,
  article,
  note,
  custom;

  /// Stable key used in `assets/dummy/items.json`.
  String get key => name;

  static ItemType fromJson(String? value) {
    return ItemType.values.firstWhere(
      (ItemType t) => t.key == value,
      orElse: () => ItemType.custom,
    );
  }
}
