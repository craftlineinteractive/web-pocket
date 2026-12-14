import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/collection.dart';
import '../models/saved_item.dart';
import '../models/tag.dart';

/// Reads the dummy JSON bundled in `assets/dummy/`.
///
/// Screens never parse JSON: they call these methods (directly for now, through
/// a repository interface later). Swapping in a real repository only means
/// replacing this class, not the widgets.
class DummyDataSource {
  const DummyDataSource();

  static const String _itemsPath = 'assets/dummy/items.json';
  static const String _collectionsPath = 'assets/dummy/collections.json';
  static const String _tagsPath = 'assets/dummy/tags.json';

  Future<List<SavedItem>> loadItems() async {
    final List<dynamic> raw = await _loadList(_itemsPath);
    return raw
        .map((dynamic e) => SavedItem.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<List<Collection>> loadCollections() async {
    final List<dynamic> raw = await _loadList(_collectionsPath);
    return raw
        .map((dynamic e) => Collection.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<List<Tag>> loadTags() async {
    final List<dynamic> raw = await _loadList(_tagsPath);
    return raw
        .map((dynamic e) => Tag.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<List<dynamic>> _loadList(String path) async {
    final String source = await rootBundle.loadString(path);
    return jsonDecode(source) as List<dynamic>;
  }
}
