import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/download_app_button.dart';
import '../../../core/widgets/premium_card.dart';
import '../../favorites/presentation/favorites_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _backupFavorites(BuildContext context, WidgetRef ref) async {
    final json = await ref.read(favoritesRepositoryProvider).exportAsJson();
    await Share.share(json, subject: 'نسخة احتياطية من المفضلة - صدقة جارية عن المسلمين');
  }

  Future<void> _restoreFavorites(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final json = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('استرجاع المفضلة'),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: const InputDecoration(hintText: 'الصق محتوى النسخة الاحتياطية (JSON) هنا'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('استرجاع'),
          ),
        ],
      ),
    );

    if (json == null || json.trim().isEmpty || !context.mounted) return;

    try {
      final count = await ref.read(favoritesRepositoryProvider).restoreFromJson(json);
      ref.invalidate(favoritesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('تم استرجاع $count عنصرًا بنجاح')));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تعذر استرجاع البيانات، تأكد من صحة النص')));
      }
    }
  }

  Future<void> _clearCache(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مسح الكاش'),
        content: const Text(
          'سيتم حذف بيانات المحتوى المخزّنة محليًا (القرآن، التفسير، الأحاديث، القصص، الصوتيات، الرقية) '
          'وإعادة تحميلها من جديد عند فتح الأقسام. لن يتم حذف مفضلتك.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('مسح')),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseHelper.instance.clearAllCachedData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم مسح الكاش بنجاح')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final fontScale = ref.watch(fontScaleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _SettingsSection(
            title: 'المظهر',
            children: [
              RadioListTile<ThemeMode>(
                title: const Text('فاتح'),
                value: ThemeMode.light,
                groupValue: themeMode,
                onChanged: (v) => ref.read(themeModeProvider.notifier).setThemeMode(v!),
              ),
              RadioListTile<ThemeMode>(
                title: const Text('داكن'),
                value: ThemeMode.dark,
                groupValue: themeMode,
                onChanged: (v) => ref.read(themeModeProvider.notifier).setThemeMode(v!),
              ),
              RadioListTile<ThemeMode>(
                title: const Text('حسب النظام'),
                value: ThemeMode.system,
                groupValue: themeMode,
                onChanged: (v) => ref.read(themeModeProvider.notifier).setThemeMode(v!),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _SettingsSection(
            title: 'حجم الخط',
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    const Text('أ', style: TextStyle(fontSize: 14)),
                    Expanded(
                      child: Slider(
                        value: fontScale,
                        min: AppConstants.minFontScale,
                        max: AppConstants.maxFontScale,
                        divisions: 8,
                        label: fontScale.toStringAsFixed(1),
                        onChanged: (v) => ref.read(fontScaleProvider.notifier).setScale(v),
                      ),
                    ),
                    const Text('أ', style: TextStyle(fontSize: 24)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _SettingsSection(
            title: 'البيانات',
            children: [
              ListTile(
                leading: const Icon(Icons.backup_rounded),
                title: const Text('نسخ احتياطي للمفضلة'),
                onTap: () => _backupFavorites(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.restore_rounded),
                title: const Text('استرجاع المفضلة'),
                onTap: () => _restoreFavorites(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.cleaning_services_rounded),
                title: const Text('مسح الكاش'),
                onTap: () => _clearCache(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _SettingsSection(
            title: 'حول التطبيق',
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('عن التطبيق'),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: AppConstants.appName,
                  applicationVersion: '1.0.0',
                  children: const [
                    Text(
                      'تطبيق مجاني بالكامل لخدمة المسلمين، يهدف لأن يكون صدقة جارية.\n'
                      'يعمل بدون إنترنت بالكامل بعد أول تحميل للمحتوى.',
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('سياسة الخصوصية'),
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => const _PrivacyPolicyDialog(),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const DownloadAppButton(),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _PrivacyPolicyDialog extends StatelessWidget {
  const _PrivacyPolicyDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('سياسة الخصوصية'),
      content: const SingleChildScrollView(
        child: Text(
          'هذا التطبيق مجاني بالكامل ولا يعرض إعلانات. جميع بياناتك (المفضلة، الإعدادات، آخر قراءة) '
          'تُخزَّن محليًا على جهازك فقط عبر قاعدة بيانات SQLite ولا تُرسل لأي خادم خارجي. '
          'عند تفعيل أي ميزة تتطلب اتصالاً بالإنترنت مستقبلاً (مثل تحديث محتوى)، سيتم إعلامك بذلك بوضوح.',
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسنًا'))],
    );
  }
}
