import 'package:flutter/material.dart';

import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/names/presentation/names_screen.dart';
import '../../features/quran/presentation/quran_list_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';

/// Centralized named routes. Feature screens that still need their full
/// data source connected (Tafsir, Hadith, Stories, Audio, Ruqyah, Search)
/// already have their folder scaffolding under lib/features/<name>/ ready
/// for the same repository -> provider -> screen pattern used by Quran
/// and Names of Allah above.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const home = '/home';
  static const quran = '/quran';
  static const names = '/names';
  static const favorites = '/favorites';
  static const settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        home: (_) => const HomeScreen(),
        quran: (_) => const QuranListScreen(),
        names: (_) => const NamesScreen(),
        favorites: (_) => const FavoritesScreen(),
        settings: (_) => const SettingsScreen(),
      };
}
