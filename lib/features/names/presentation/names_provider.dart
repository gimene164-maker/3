import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_helper.dart';
import '../data/names_repository.dart';
import '../domain/name_of_allah.dart';

final namesRepositoryProvider = Provider<NamesRepository>(
  (ref) => NamesRepository(DatabaseHelper.instance),
);

final namesListProvider = FutureProvider.autoDispose<List<NameOfAllah>>((ref) async {
  final repo = ref.watch(namesRepositoryProvider);
  return repo.getAll();
});

final namesSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

final namesSearchResultsProvider = FutureProvider.autoDispose<List<NameOfAllah>>((ref) async {
  final query = ref.watch(namesSearchQueryProvider).trim();
  final repo = ref.watch(namesRepositoryProvider);
  if (query.isEmpty) return repo.getAll();
  return repo.search(query);
});
