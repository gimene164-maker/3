import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_helper.dart';
import '../data/quran_repository.dart';
import '../domain/quran_models.dart';

final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => QuranRepository(DatabaseHelper.instance),
);

final surahListProvider = FutureProvider.autoDispose<List<Surah>>((ref) {
  return ref.watch(quranRepositoryProvider).getAllSurahs();
});

final surahSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

final surahSearchResultsProvider = FutureProvider.autoDispose<List<Surah>>((ref) async {
  final query = ref.watch(surahSearchQueryProvider).trim();
  final repo = ref.watch(quranRepositoryProvider);
  return query.isEmpty ? repo.getAllSurahs() : repo.searchSurahs(query);
});

final ayahsForSurahProvider =
    FutureProvider.autoDispose.family<List<Ayah>, int>((ref, surahId) {
  return ref.watch(quranRepositoryProvider).getAyahsForSurah(surahId);
});

final lastReadProvider = FutureProvider.autoDispose<LastRead?>((ref) {
  return ref.watch(quranRepositoryProvider).getLastRead();
});
