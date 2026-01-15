import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import '../models/app_theme_mode.dart';

class AppTheme {
  AppTheme._();

  static ThemeData getTheme(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return _buildTheme(
          primary: const Color(0xFF6366F1),
          primaryDark: const Color(0xFF4F46E5),
          accent: const Color(0xFFF59E0B),
          background: const Color(0xFFF8FAFC),
          surface: Colors.white,
          isDark: false,
        );
      case AppThemeMode.dark:
        return _buildTheme(
          primary: const Color(0xFF818CF8),
          primaryDark: const Color(0xFF6366F1),
          accent: const Color(0xFFFBBF24),
          background: const Color(0xFF0F172A),
          surface: const Color(0xFF1E293B),
          isDark: true,
        );
      case AppThemeMode.sage:
        return _buildTheme(
          primary: AppColors.primary,
          primaryDark: AppColors.primaryDark,
          accent: AppColors.accent,
          background: AppColors.background,
          surface: AppColors.surface,
          isDark: false,
        );
      case AppThemeMode.ocean:
        return _buildTheme(
          primary: const Color(0xFF0EA5E9),
          primaryDark: const Color(0xFF0284C7),
          accent: const Color(0xFF14B8A6),
          background: const Color(0xFFF0F9FF),
          surface: Colors.white,
          isDark: false,
        );
      case AppThemeMode.sunset:
        return _buildTheme(
          primary: const Color(0xFFF97316),
          primaryDark: const Color(0xFFEA580C),
          accent: const Color(0xFFEF4444),
          background: const Color(0xFFFFF7ED),
          surface: Colors.white,
          isDark: false,
        );
    }
  }

  static ThemeData _buildTheme({
    required Color primary,
    required Color primaryDark,
    required Color accent,
    required Color background,
    required Color surface,
    required bool isDark,
  }) {
    final textPrimary = isDark ? Colors.white : const Color(0xFF2D332E);
    final textSecondary = isDark ? Colors.white70 : const Color(0xFF586159);
    final textOnPrimary = Colors.white;
    final outline = isDark ? Colors.white12 : const Color(0xFFDEDFDB);
    final error = const Color(0xFFBC4749);

    final base = isDark ? ThemeData.dark() : ThemeData.light();

    return base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primary,
        onPrimary: textOnPrimary,
        secondary: accent,
        onSecondary: textOnPrimary,
        error: error,
        onError: textOnPrimary,
        surface: surface,
        onSurface: textPrimary,
        outline: outline,
      ),
      textTheme: GoogleFonts.notoSansJpTextTheme(base.textTheme).apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: textOnPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.notoSansJp(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.notoSansJp(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.notoSansJp(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: 0.1),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        selectedIconTheme: IconThemeData(color: primary),
        unselectedIconTheme: IconThemeData(color: textSecondary),
        selectedLabelTextStyle: GoogleFonts.notoSansJp(
          color: primary,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: GoogleFonts.notoSansJp(
          color: textSecondary,
          fontSize: 12,
        ),
        indicatorColor: primary.withValues(alpha: 0.1),
      ),
      useMaterial3: true,
    );
  }

  // 後方互換のため
  static ThemeData get light => getTheme(AppThemeMode.sage);
}
