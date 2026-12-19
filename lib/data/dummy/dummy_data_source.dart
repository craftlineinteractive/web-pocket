import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/collection.dart';
import '../models/item_type.dart';
import '../models/saved_item.dart';
import '../models/tag.dart';

/// Reads the dummy JSON bundled in `assets/dummy/`.
///
/// Still used by S06 and S07 (not converted to the database yet) through
/// [LibraryLoader]. Screens never parse JSON themselves.
class DummyDataSource {
  const DummyDataSource();

  static const String _itemsPath = 'assets/dummy/items.json';
  static const String _collectionsPath = 'assets/dummy/collections.json';
  static const String _tagsPath = 'assets/dummy/tags.json';

  Future<List<SavedItem>> loadItems() async {
    final DateTime now = DateTime.now().toUtc();
    final List<dynamic> rawItems = await _loadList(_itemsPath);
    final List<dynamic> rawTags = await _loadList(_tagsPath);
    final Map<String, Tag> tagsById = <String, Tag>{
      for (final dynamic e in rawTags)
        (e as Map<String, dynamic>)['id'] as String: Tag(
          id: e['id'] as String,
          name: e['name'] as String,
        ),
    };
    return rawItems
        .map((dynamic e) {
          final Map<String, dynamic> json = e as Map<String, dynamic>;
          final DateTime createdAt = _parseRelativeLabel(
            json['savedAtLabel'] as String? ?? '2 days ago',
            now,
          );
          final List<String> tagIds =
              (json['tagIds'] as List<dynamic>? ?? <dynamic>[]).cast<String>();
          return SavedItem(
            id: json['id'] as String,
            type: ItemType.fromJson(json['type'] as String?),
            title: json['title'] as String,
            url: json['url'] as String?,
            source: json['source'] as String?,
            description: json['description'] as String?,
            collectionId: json['collectionId'] as String?,
            isFavorite: json['isFavorite'] as bool? ?? false,
            thumbnailKey: json['thumbnailKey'] as String?,
            createdAt: createdAt,
            updatedAt: createdAt,
            tags: <Tag>[
              for (final String id in tagIds)
                if (tagsById[id] != null) tagsById[id]!,
            ],
          );
        })
        .toList(growable: false);
  }

  Future<List<Collection>> loadCollections() async {
    final DateTime now = DateTime.now().toUtc();
    final List<dynamic> raw = await _loadList(_collectionsPath);
    return raw
        .map((dynamic e) {
          final Map<String, dynamic> json = e as Map<String, dynamic>;
          final DateTime updatedAt = _parseRelativeLabel(
            json['updatedAtLabel'] as String? ?? 'Recently',
            now,
          );
          return Collection(
            id: json['id'] as String,
            name: json['name'] as String,
            iconKey: json['iconKey'] as String? ?? 'folder',
            description: json['description'] as String?,
            createdAt: updatedAt,
            updatedAt: updatedAt,
          );
        })
        .toList(growable: false);
  }

  Future<List<Tag>> loadTags() async {
    final List<dynamic> raw = await _loadList(_tagsPath);
    return raw
        .map((dynamic e) {
          final Map<String, dynamic> json = e as Map<String, dynamic>;
          return Tag(id: json['id'] as String, name: json['name'] as String);
        })
        .toList(growable: false);
  }

  /// Turns the legacy preformatted dummy labels ("2 hours ago", "Yesterday",
  /// "1 week ago", ...) into timestamps so the screens can format them through
  /// the single time-label helper.
  static DateTime _parseRelativeLabel(String label, DateTime now) {
    final String lower = label.toLowerCase().trim();
    if (lower == 'yesterday') {
      return now.subtract(const Duration(hours: 26));
    }
    final RegExpMatch? match = RegExp(
      r'^(?:(\d+)\s+)?(minute|hour|day|week|month|year)s?\s+ago$',
    ).firstMatch(lower);
    if (match == null) {
      return now.subtract(const Duration(days: 2));
    }
    final int amount = int.tryParse(match.group(1) ?? '') ?? 1;
    switch (match.group(2)) {
      case 'minute':
        return now.subtract(Duration(minutes: amount));
      case 'hour':
        return now.subtract(Duration(hours: amount));
      case 'day':
        return now.subtract(Duration(days: amount));
      case 'week':
        return now.subtract(Duration(days: 7 * amount));
      case 'month':
        return now.subtract(Duration(days: 30 * amount));
      case 'year':
      default:
        return now.subtract(Duration(days: 365 * amount));
    }
  }

  Future<List<dynamic>> _loadList(String path) async {
    final String source = await rootBundle.loadString(path);
    return jsonDecode(source) as List<dynamic>;
  }
}
