/// Central place for app-wide constant values.
/// Keeping these in one file avoids magic numbers/strings scattered
/// across the codebase (SOLID: single responsibility for configuration).
class AppConstants {
  AppConstants._();

  static const String appName = 'صدقة جارية عن المسلمين';
  static const String appNameEnglish = 'Sadaqah Jariyah for Muslims';

  // Database
  static const String dbName = 'sadaqah_jariyah.db';
  static const int dbVersion = 1;

  // Shared Preferences keys
  static const String prefThemeMode = 'pref_theme_mode';
  static const String prefFontScale = 'pref_font_scale';
  static const String prefLastReadSurah = 'pref_last_read_surah';
  static const String prefLastReadAyah = 'pref_last_read_ayah';
  static const String prefLocale = 'pref_locale';

  // Store links – update with the real published listings before release.
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.sadaqahjariyah.app';
  static const String appStoreUrl =
      'https://apps.apple.com/app/id0000000000';

  // Direct APK download link (for sideloading / website distribution).
  // Point this at your GitHub Release asset or hosting bucket.
  static const String directApkDownloadUrl =
      'https://github.com/your-org/sadaqah-jariyah/releases/latest/download/sadaqah-jariyah.apk';

  static const double defaultFontScale = 1.0;
  static const double minFontScale = 0.8;
  static const double maxFontScale = 1.6;

  static const List<String> dailyDuas = [
    'اللهم اجعل هذا اليوم عامرًا بالخير والبركة',
    'اللهم إني أسألك علمًا نافعًا ورزقًا طيبًا وعملًا متقبلًا',
    'ربنا آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار',
    'اللهم أعنّي على ذكرك وشكرك وحسن عبادتك',
    'اللهم اهدني وسددني',
    'اللهم إني أسألك الهدى والتقى والعفاف والغنى',
    'ربِّ اشرح لي صدري ويسر لي أمري',
  ];
}
