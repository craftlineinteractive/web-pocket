import '../domain/validators.dart';
import '../models/saved_item.dart';

/// Maximum number of collection lines in one share text.
const int kCollectionShareMaxItems = 50;

/// Share-out text for one item.
///
/// Link-type items (website, social, video, image, article): `Title\nURL`.
/// Notes and custom items: `Title\nDescription`. When the second line is
/// absent or empty only the title is shared.
String buildItemShareText(SavedItem item) {
  final String? second = requiresUrl(item.type)
      ? item.url
      : item.description;
  if (second == null || second.isEmpty) return item.title;
  return '${item.title}\n$second';
}

/// Subject for the share sheet (email apps use it as the subject line).
String buildItemShareSubject(SavedItem item) => item.title;

/// Share-out text for one collection.
///
/// First line is the collection name. Up to [kCollectionShareMaxItems] items
/// follow as `- Title (URL)` (the URL part is omitted when absent). A final
/// `+N more` line is added when items were truncated. An empty collection
/// shares just the name.
String buildCollectionShareText(String name, List<SavedItem> items) {
  final StringBuffer buffer = StringBuffer(name);
  final int shown = items.length > kCollectionShareMaxItems
      ? kCollectionShareMaxItems
      : items.length;
  for (int i = 0; i < shown; i++) {
    final SavedItem item = items[i];
    buffer.write('\n- ${item.title}');
    if (item.url != null && item.url!.isNotEmpty) {
      buffer.write(' (${item.url})');
    }
  }
  if (items.length > kCollectionShareMaxItems) {
    buffer.write('\n+${items.length - kCollectionShareMaxItems} more');
  }
  return buffer.toString();
}
