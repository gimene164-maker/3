import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/skeleton_loader.dart';
import 'quran_provider.dart';
import 'surah_reader_screen.dart';

class QuranListScreen extends ConsumerWidget {
  const QuranListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahsAsync = ref.watch(surahSearchResultsProvider);
    final lastReadAsync = ref.watch(lastReadProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('القرآن الكريم')),
      body: Column(
        children: [
          lastReadAsync.maybeWhen(
            data: (lastRead) {
              if (lastRead == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
                child: PremiumCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SurahReaderScreen(
                        surahId: lastRead.surahId,
                        initialAyah: lastRead.ayahNumber,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.menu_book_rounded, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'متابعة آخر قراءة',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    ],
                  ),
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextField(
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'ابحث باسم السورة...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => ref.read(surahSearchQueryProvider.notifier).state = value,
            ),
          ),
          Expanded(
            child: surahsAsync.when(
              loading: () => const SkeletonList(itemCount: 10),
              error: (err, _) => Center(child: Text('تعذر تحميل السور: $err')),
              data: (surahs) => ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: surahs.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final surah = surahs[index];
                  return PremiumCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SurahReaderScreen(surahId: surah.id)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                          foregroundColor: Theme.of(context).colorScheme.primary,
                          child: Text('${surah.id}'),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(surah.nameAr, style: Theme.of(context).textTheme.titleMedium),
                              Text(
                                '${surah.revelationPlace} • ${surah.ayahCount} آية',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
