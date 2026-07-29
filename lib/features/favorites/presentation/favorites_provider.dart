import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_helper.dart';
import '../data/favorites_repository.dart';
import '../domain/favorite_item.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepository(DatabaseHelper.instance),
);

/// Holds the full favorites list in memory, refreshed after every mutation.
/// Screens (Quran, Hadith, Names, Stories, Tafsir, Audio) call
/// `ref.read(favoritesProvider.notifier).toggle(...)` to favorite/unfavorite
/// an item, and the Favorites screen listens to the same provider so the
/// UI stays in sync everywhere instantly.
class FavoritesNotifier extends StateNotifier<AsyncValue<List<FavoriteItem>>> {
  FavoritesNotifier(this._repository) : super(const AsyncValue.loading()) {
    refresh();
  }

  final FavoritesRepository _repository;

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final items = await _repository.getAll();
      state = AsyncValue.data(items);
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  Future<void> toggle(FavoriteItem item) async {
    await _repository.toggle(item);
    await refresh();
  }

  Future<bool> isFavorite(FavoriteType type, String itemId) {
    return _repository.isFavorite(type, itemId);
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, AsyncValue<List<FavoriteItem>>>(
  (ref) => FavoritesNotifier(ref.watch(favoritesRepositoryProvider)),
);
