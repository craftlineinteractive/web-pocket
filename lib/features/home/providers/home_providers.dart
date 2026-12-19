import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/repository_providers.dart';
import '../../../data/models/collection_summary.dart';
import '../../../data/models/saved_item.dart';

/// S01 "Recently Saved": the three newest items.
final StreamProvider<List<SavedItem>> recentItemsProvider =
    StreamProvider<List<SavedItem>>((Ref ref) {
      return ref.watch(itemRepositoryProvider).watchRecent(limit: 3);
    });

/// S01 "My Collections": the first two collections with derived counts.
final StreamProvider<List<CollectionSummary>> homeCollectionsProvider =
    StreamProvider<List<CollectionSummary>>((Ref ref) {
      return ref
          .watch(collectionRepositoryProvider)
          .watchAll()
          .map(
            (List<CollectionSummary> all) =>
                all.take(2).toList(growable: false),
          );
    });
