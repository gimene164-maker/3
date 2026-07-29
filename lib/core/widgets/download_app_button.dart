import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_constants.dart';
import '../theme/app_theme.dart';

/// "زر تنزيل التطبيق" — lets the user (re)download / install the app,
/// or share its download link with others (which is itself a small
/// sadaqah jariyah: every install triggered by the share may carry reward).
///
/// Tapping it opens a bottom sheet with the three realistic distribution
/// channels for a Flutter app: Google Play, the App Store, and a direct
/// APK link for sideloading/web distribution. Update the URLs in
/// [AppConstants] once the app is actually published.
class DownloadAppButton extends StatelessWidget {
  const DownloadAppButton({super.key, this.expanded = true});

  final bool expanded;

  Future<void> _openLink(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح الرابط، حاول مرة أخرى لاحقًا')),
      );
    }
  }

  void _showSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'تنزيل التطبيق',
                textAlign: TextAlign.center,
                style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.md),
              _DownloadOption(
                icon: Icons.shop_outlined,
                label: 'Google Play',
                onTap: () => _openLink(sheetContext, AppConstants.playStoreUrl),
              ),
              const SizedBox(height: AppSpacing.sm),
              _DownloadOption(
                icon: Icons.apple,
                label: 'App Store',
                onTap: () => _openLink(sheetContext, AppConstants.appStoreUrl),
              ),
              const SizedBox(height: AppSpacing.sm),
              _DownloadOption(
                icon: Icons.android,
                label: 'تنزيل مباشر (APK)',
                onTap: () => _openLink(sheetContext, AppConstants.directApkDownloadUrl),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton.icon(
      onPressed: () => _showSheet(context),
      icon: const Icon(Icons.download_rounded),
      label: const Text('تنزيل التطبيق'),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class _DownloadOption extends StatelessWidget {
  const _DownloadOption({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      tileColor: theme.colorScheme.surfaceContainerHighest,
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(label, style: theme.textTheme.titleMedium),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
    );
  }
}
