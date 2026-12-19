import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/repository_providers.dart';

/// Controller for item write actions (favorite, delete, move, tags).
/// `state.isLoading` is the submitting flag and blocks a second action.
class ItemActionsController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  Future<void> _run(Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading<void>();
    try {
      await action();
      state = const AsyncData<void>(null);
    } catch (error, stack) {
      state = AsyncError<void>(error, stack);
      rethrow;
    }
  }

  Future<void> setFavorite(String id, bool isFavorite) {
    return _run(
      () => ref.read(itemRepositoryProvider).setFavorite(id, isFavorite),
    );
  }

  Future<void> delete(String id) {
    return _run(() => ref.read(itemRepositoryProvider).delete(id));
  }

  Future<void> moveToCollection(String id, String? collectionId) {
    return _run(
      () => ref
          .read(itemRepositoryProvider)
          .moveToCollection(id, collectionId),
    );
  }

  Future<void> setTags(String id, List<String> tagNames) {
    return _run(() => ref.read(itemRepositoryProvider).setTags(id, tagNames));
  }

  Future<void> removeFromCollection(String id) => moveToCollection(id, null);
}

final NotifierProvider<ItemActionsController, AsyncValue<void>>
itemActionsControllerProvider =
    NotifierProvider<ItemActionsController, AsyncValue<void>>(
      ItemActionsController.new,
    );
