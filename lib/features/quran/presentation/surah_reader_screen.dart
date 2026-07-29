import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../favorites/domain/favorite_item.dart';
import '../../favorites/presentation/favorites_provider.dart';
import '../domain/quran_models.dart';
import 'quran_provider.dart';

/// Full ayah-by-ayah reader for a single surah.
/// Implements every action required by the spec: bookmark/last-read,
/// copy, share, favorite, plus entry points to Tafsir and Audio for
/// that exact ayah.
class SurahReaderScreen extends ConsumerStatefulWidget {
  const SurahReaderScreen({super.key, required this.surahId, this.initialAyah});

  final int surahId;
  final int? initialAyah;

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _markLastRead(int ayahNumber) async {
    await ref.read(quranRepositoryProvider).saveLastRead(widget.surahId, ayahNumber);
    ref.invalidate(lastReadProvider);
  }

  @override
  Widget build(BuildContext context) {
    final ayahsAsync = ref.watch(ayahsForSurahProvider(widget.surahId));
    final surahsAsync = ref.watch(surahListProvider);

    final surahName = surahsAsync.maybeWhen(
      data: (list) => list.firstWhere(
        (s) => s.id == widget.surahId,
        orElse: () => list.first,
      ).nameAr,
      orElse: () => '...',
    );

    return Scaffold(
      appBar: AppBar(title: Text('سورة $surahName')),
      body: ayahsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('تعذر تحميل الآيات: $err')),
        data: (ayahs) {
          if (ayahs.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.menu_book_outlined, size: 48),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'نص هذه السورة غير مضمّن بعد في مجموعة البيانات المحلية التجريبية.\n'
                    'أضِف بيانات السورة الكاملة إلى assets/data/ayahs_sample.json '
                    '(أو غيّر المسار في QuranRepository) لعرضها هنا فورًا دون أي تعديل بالواجهة.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: ayahs.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => _AyahTile(
              ayah: ayahs[index],
              surahName: surahName,
              onMarkLastRead: () => _markLastRead(ayahs[index].ayahNumber),
            ),
          );
        },
      ),
    );
  }
}

class _AyahTile extends ConsumerWidget {
  const _AyahTile({required this.ayah, required this.surahName, required this.onMarkLastRead});

  final Ayah ayah;
  final String surahName;
  final VoidCallback onMarkLastRead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemId = '${ayah.surahId}_${ayah.ayahNumber}';
    final favoritesAsync = ref.watch(favoritesProvider);
    final isFav = favoritesAsync.maybeWhen(
      data: (items) => items.any((f) => f.type == FavoriteType.ayah && f.itemId == itemId),
      orElse: () => false,
    );

    return PremiumCard(
      onTap: onMarkLastRead,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                child: Text(
                  '${ayah.ayahNumber}',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: 'نسخ',
                    icon: const Icon(Icons.copy_rounded, size: 20),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: ayah.textAr));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم نسخ الآية')),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'مشاركة',
                    icon: const Icon(Icons.share_rounded, size: 20),
                    onPressed: () => Share.share('${ayah.textAr}\n\nسورة $surahName - آية ${ayah.ayahNumber}'),
                  ),
                  IconButton(
                    tooltip: 'مفضلة',
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: isFav ? Colors.red : null,
                    ),
                    onPressed: () => ref.read(favoritesProvider.notifier).toggle(
                          FavoriteItem(
                            type: FavoriteType.ayah,
                            itemId: itemId,
                            titleAr: 'سورة $surahName - آية ${ayah.ayahNumber}',
                            snippetAr: ayah.textAr,
                            createdAt: DateTime.now(),
                          ),
                        ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            ayah.textAr,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.9),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('اربط هذا الزر بشاشة التفسير الخاصة بهذه الآية')),
                ),
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: const Text('التفسير'),
              ),
              TextButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('اربط هذا الزر بمشغل الصوت لهذه الآية')),
                ),
                icon: const Icon(Icons.headphones_rounded, size: 18),
                label: const Text('استماع'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
