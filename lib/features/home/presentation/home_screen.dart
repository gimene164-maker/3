import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/download_app_button.dart';
import '../../../core/widgets/premium_card.dart';
import '../../names/presentation/names_screen.dart';
import '../../quran/presentation/quran_list_screen.dart';
import '../../favorites/presentation/favorites_screen.dart';
import '../../settings/presentation/settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Deterministic "dua of the day" — rotates through the curated list
  /// based on the day of the year, so it changes daily without any
  /// network call (offline-first).
  String get _todaysDua {
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    return AppConstants.dailyDuas[dayOfYear % AppConstants.dailyDuas.length];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final sections = <_SectionItem>[
      _SectionItem('القرآن الكريم', Icons.menu_book_rounded,
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QuranListScreen()))),
      _SectionItem('التفسير', Icons.auto_stories_rounded, () => _comingSoon(context, 'التفسير')),
      _SectionItem('الأحاديث', Icons.format_quote_rounded, () => _comingSoon(context, 'الأحاديث')),
      _SectionItem('القصص الإسلامية', Icons.collections_bookmark_rounded,
          () => _comingSoon(context, 'القصص الإسلامية')),
      _SectionItem('التلاوات', Icons.headphones_rounded, () => _comingSoon(context, 'التلاوات')),
      _SectionItem('الرقية الشرعية', Icons.shield_moon_rounded, () => _comingSoon(context, 'الرقية الشرعية')),
      _SectionItem('أسماء الله الحسنى', Icons.star_rounded,
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NamesScreen()))),
      _SectionItem('الباحث الإسلامي', Icons.search_rounded, () => _comingSoon(context, 'الباحث الإسلامي')),
      _SectionItem('المفضلة', Icons.favorite_rounded,
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FavoritesScreen()))),
      _SectionItem('الإعدادات', Icons.settings_rounded,
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()))),
    ];

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(_todaysDua, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'تبديل المظهر',
                      onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
                      icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.05,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = sections[index];
                    return HomeSectionCard(title: item.title, icon: item.icon, onTap: item.onTap);
                  },
                  childCount: sections.length,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
              sliver: SliverToBoxAdapter(child: DownloadAppButton()),
            ),
          ],
        ),
      ),
    );
  }

  void _comingSoon(BuildContext context, String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('قسم "$section" جاهز البنية ويحتاج توصيل بيانات المحتوى.')),
    );
  }
}

class _SectionItem {
  const _SectionItem(this.title, this.icon, this.onTap);
  final String title;
  final IconData icon;
  final VoidCallback onTap;
}
