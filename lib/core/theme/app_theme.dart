import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized design language: colors, typography, shapes and elevations.
/// Every screen pulls visual values from here — never hard-codes colors —
/// so the "premium CSS-equivalent" design language stays consistent app-wide.
class AppColors {
  AppColors._();

  // Light theme — White / Gold / Soft Gray
  static const Color lightBackground = Color(0xFFFAF8F3);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightGold = Color(0xFFC9A227);
  static const Color lightGoldDeep = Color(0xFFA9811A);
  static const Color lightSoftGray = Color(0xFFEDEAE2);
  static const Color lightTextPrimary = Color(0xFF221F17);
  static const Color lightTextSecondary = Color(0xFF6B6558);

  // Dark theme — Black / Silver / Gold
  static const Color darkBackground = Color(0xFF0E0D0B);
  static const Color darkSurface = Color(0xFF19170F);
  static const Color darkGold = Color(0xFFE0BB4C);
  static const Color darkSilver = Color(0xFFC7C7CC);
  static const Color darkTextPrimary = Color(0xFFF5F3EC);
  static const Color darkTextSecondary = Color(0xFFB7B3A6);
}

class AppRadius {
  AppRadius._();
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 32;
}

class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// App shadows — Flutter's equivalent of a soft, elegant CSS box-shadow.
class AppShadows {
  AppShadows._();

  static List<BoxShadow> card(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark
            ? Colors.black.withOpacity(0.45)
            : AppColors.lightGoldDeep.withOpacity(0.10),
        blurRadius: 20,
        offset: const Offset(0, 10),
        spreadRadius: -6,
      ),
      BoxShadow(
        color: isDark ? Colors.black.withOpacity(0.25) : Colors.black.withOpacity(0.04),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ];
  }
}

class AppTheme {
  AppTheme._();

  /// We default to Google Fonts' Cairo (fetched once, then cached by the
  /// package for full offline use afterwards). To ship fully offline from
  /// the very first launch, bundle the Cairo/Tajawal .ttf files under
  /// assets/fonts/ (see pubspec.yaml) and replace GoogleFonts.cairoTextTheme
  /// with TextTheme(fontFamily: 'Cairo', ...).
  static TextTheme _textTheme(TextTheme base, Color color) {
    return GoogleFonts.cairoTextTheme(base).apply(
      bodyColor: color,
      displayColor: color,
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      brightness: Brightness.light,
      primary: AppColors.lightGold,
      onPrimary: Colors.white,
      secondary: AppColors.lightGoldDeep,
      onSecondary: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightTextPrimary,
      surfaceContainerHighest: AppColors.lightSoftGray,
      error: Color(0xFFB3261E),
      onError: Colors.white,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: Brightness.light);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.lightBackground,
      textTheme: _textTheme(base.textTheme, AppColors.lightTextPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBackground,
        foregroundColor: AppColors.lightTextPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.cairo(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.lightTextPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lightGold,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.lightSoftGray,
        labelStyle: GoogleFonts.cairo(color: AppColors.lightTextPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.lightSoftGray, thickness: 1),
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: AppColors.darkGold,
      onPrimary: Colors.black,
      secondary: AppColors.darkSilver,
      onSecondary: Colors.black,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkTextPrimary,
      surfaceContainerHighest: Color(0xFF241F14),
      error: Color(0xFFF2B8B5),
      onError: Colors.black,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: Brightness.dark);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme: _textTheme(base.textTheme, AppColors.darkTextPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.cairo(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.darkGold,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkGold,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: const Color(0xFF241F14),
        labelStyle: GoogleFonts.cairo(color: AppColors.darkTextPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFF2A2517), thickness: 1),
    );
  }
}
