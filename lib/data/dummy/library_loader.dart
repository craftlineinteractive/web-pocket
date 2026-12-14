import '../models/collection.dart';
import '../models/saved_item.dart';
import '../models/tag.dart';
import 'dummy_data_source.dart';
import 'library_snapshot.dart';

/// Loads the dummy library once per app run and caches the future.
///
/// Not a state-management solution: screens consume this with a FutureBuilder.
/// A real repository later replaces [DummyDataSource]; this class keeps the
/// screens free of JSON parsing.
abstract final class LibraryLoader {
  static final DummyDataSource _source = const DummyDataSource();
  static Future<LibrarySnapshot>? _cached;

  static Future<LibrarySnapshot> load() => _cached ??= _load();

  /// Test hook: forget the cached snapshot.
  static void reset() => _cached = null;

  /// Test hook: inject an already-parsed snapshot so widget tests do not have
  /// to complete a platform-channel asset load inside fake async.
  static void prime(LibrarySnapshot snapshot) {
    _cached = Future<LibrarySnapshot>.value(snapshot);
  }

  static Future<LibrarySnapshot> _load() async {
    final List<SavedItem> items = await _source.loadItems();
    final List<Collection> collections = await _source.loadCollections();
    final List<Tag> tags = await _source.loadTags();
    return LibrarySnapshot(items: items, collections: collections, tags: tags);
  }
}
