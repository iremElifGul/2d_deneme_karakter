import 'package:flutter/material.dart';

/// Warm Vintage Atelier & Magical Realism theme palette for "Dikiş Payı".
class AppColors {
  static const Color parchment = Color(0xFFF6EFE4);
  static const Color parchmentDark = Color(0xFFE9DEC9);
  static const Color velvetBurgundy = Color(0xFF6B1D2F);
  static const Color velvetBurgundyLight = Color(0xFF8C2A41);
  static const Color antiqueGold = Color(0xFFC9A25B);
  static const Color antiqueGoldLight = Color(0xFFE6C98C);
  static const Color midnightNavy = Color(0xFF1A2238);
  static const Color midnightNavySoft = Color(0xFF283350);
  static const Color charcoalInk = Color(0xFF2B2124);
  static const Color mutedInk = Color(0xFF6B5B5E);
  static const Color mirrorGlow = Color(0xFFD9C3F0);
  static const Color emeraldSuccess = Color(0xFF2E6F5E);
  static const Color dangerCrimson = Color(0xFFB3323E);
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.velvetBurgundy,
        primary: AppColors.velvetBurgundy,
        onPrimary: AppColors.parchment,
        secondary: AppColors.antiqueGold,
        onSecondary: AppColors.midnightNavy,
        tertiary: AppColors.midnightNavy,
        surface: AppColors.parchment,
        onSurface: AppColors.charcoalInk,
      ),
      scaffoldBackgroundColor: AppColors.parchment,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.midnightNavy,
        foregroundColor: AppColors.parchment,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: AppColors.parchment,
        ),
      ),
      textTheme: base.textTheme.copyWith(
        displaySmall: const TextStyle(
          fontFamily: 'Georgia',
          fontWeight: FontWeight.bold,
          color: AppColors.charcoalInk,
          letterSpacing: 0.4,
        ),
        headlineSmall: const TextStyle(
          fontFamily: 'Georgia',
          fontWeight: FontWeight.w600,
          color: AppColors.charcoalInk,
        ),
        titleLarge: const TextStyle(
          fontFamily: 'Georgia',
          fontWeight: FontWeight.w600,
          color: AppColors.charcoalInk,
        ),
        bodyMedium: const TextStyle(
          color: AppColors.charcoalInk,
          height: 1.45,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.velvetBurgundy,
          foregroundColor: AppColors.parchment,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.antiqueGold, width: 1),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.88),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.antiqueGold.withValues(alpha: 0.45)),
        ),
      ),
    );
  }
}
