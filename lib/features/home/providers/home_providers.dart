import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/repository_providers.dart';
import '../../../data/models/collection_summary.dart';

/// S01 session state: active type chip (index into `kFilterOptions`).
class HomeFilterController extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    state = index;
  }
}

final NotifierProvider<HomeFilterController, int> homeFilterProvider =
    NotifierProvider.autoDispose<HomeFilterController, int>(
      HomeFilterController.new,
    );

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
