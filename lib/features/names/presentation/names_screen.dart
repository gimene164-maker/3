import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../favorites/domain/favorite_item.dart';
import '../../favorites/presentation/favorites_provider.dart';
import '../domain/name_of_allah.dart';
import 'names_provider.dart';

class NamesScreen extends ConsumerWidget {
  const NamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(namesSearchResultsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('أسماء الله الحسنى')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextField(
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'ابحث في أسماء الله الحسنى...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => ref.read(namesSearchQueryProvider.notifier).state = value,
            ),
          ),
          Expanded(
            child: resultsAsync.when(
              loading: () => const SkeletonList(),
              error: (err, _) => Center(child: Text('تعذر تحميل الأسماء: $err')),
              data: (names) {
                if (names.isEmpty) {
                  return const Center(child: Text('لا توجد نتائج مطابقة'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.sm,
                    crossAxisSpacing: AppSpacing.sm,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: names.length,
                  itemBuilder: (context, index) {
                    final name = names[index];
                    return _NameCard(name: name);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NameCard extends ConsumerWidget {
  const _NameCard({required this.name});

  final NameOfAllah name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PremiumCard(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        builder: (_) => _NameDetailSheet(name: name),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${name.id}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            name.nameAr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            name.meaningAr,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _NameDetailSheet extends ConsumerWidget {
  const _NameDetailSheet({required this.name});

  final NameOfAllah name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemId = 'name_${name.id}';
    final favoritesAsync = ref.watch(favoritesProvider);
    final isFav = favoritesAsync.maybeWhen(
      data: (items) => items.any((f) => f.type == FavoriteType.name && f.itemId == itemId),
      orElse: () => false,
    );

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ListView(
          controller: scrollController,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name.nameAr, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                IconButton(
                  icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : null),
                  onPressed: () => ref.read(favoritesProvider.notifier).toggle(
                        FavoriteItem(
                          type: FavoriteType.name,
                          itemId: itemId,
                          titleAr: name.nameAr,
                          snippetAr: name.meaningAr,
                          createdAt: DateTime.now(),
                        ),
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _DetailSection(title: 'المعنى', content: name.meaningAr),
            _DetailSection(title: 'الشرح', content: name.explanationAr),
            _DetailSection(title: 'الدليل', content: name.evidenceAr),
            _DetailSection(title: 'الفوائد والأثر', content: name.benefitsAr),
          ],
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(content, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
