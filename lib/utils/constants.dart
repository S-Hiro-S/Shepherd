import 'package:flutter/material.dart';

/// アプリケーションカラー定数
class AppColors {
  AppColors._();

  // Primary colors
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);

  // Secondary colors
  static const Color secondary = Color(0xFF3B82F6);
  static const Color secondaryLight = Color(0xFF60A5FA);
  static const Color secondaryDark = Color(0xFF2563EB);

  // Accent color (羊飼いの杖：ゴールド)
  static const Color accent = Color(0xFFFBBF24);
  static const Color accentLight = Color(0xFFFCD34D);
  static const Color accentDark = Color(0xFFF59E0B);

  // Success
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color successDark = Color(0xFF059669);

  // Error
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFF87171);
  static const Color errorDark = Color(0xFFDC2626);

  // Warning
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color warningDark = Color(0xFFD97706);

  // Neutral
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color outline = Color(0xFFE2E8F0);
  static const Color outlineVariant = Color(0xFFCBD5E1);

  // Text
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
}

/// アプリケーションサイズ定数
class AppSizes {
  AppSizes._();

  // Padding / Margin
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Border radius
  static const double radiusSm = 6.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;

  // Font sizes (タブレット最適化)
  static const double fontXs = 12.0;
  static const double fontSm = 14.0;
  static const double fontMd = 18.0;
  static const double fontLg = 22.0;
  static const double fontXl = 28.0;
  static const double fontXxl = 36.0;
  static const double fontDisplay = 48.0;

  // Component sizes
  static const double buttonHeight = 56.0;
  static const double buttonHeightSm = 48.0;
  static const double inputHeight = 56.0;
  static const double iconSizeSm = 16.0;
  static const double iconSizeMd = 24.0;
  static const double iconSizeLg = 32.0;
  static const double checkboxSize = 24.0;
  static const double minTouchTarget = 48.0;

  // Layout
  static const double sidebarWidth = 264.0;
  static const double settingsPanelWidth = 384.0;
  static const double maxSearchBarWidth = 600.0;
  static const double cardPadding = 8.0;
}

/// アプリケーションデュレーション定数
class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration screenTransition = Duration(milliseconds: 300);
}
