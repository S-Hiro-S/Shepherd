import 'package:flutter/material.dart';

enum AppThemeMode {
  light,
  dark,
  sage,    // 現在のセージグリーン
  ocean,   // ブルー系
  sunset,  // オレンジ・暖色系
}

extension AppThemeModeExtension on AppThemeMode {
  String get label {
    switch (this) {
      case AppThemeMode.light:
        return 'ライト';
      case AppThemeMode.dark:
        return 'ダーク';
      case AppThemeMode.sage:
        return 'セージグリーン';
      case AppThemeMode.ocean:
        return 'オーシャンブルー';
      case AppThemeMode.sunset:
        return 'サンセット';
    }
  }

  String get description {
    switch (this) {
      case AppThemeMode.light:
        return '明るいシンプルなテーマ';
      case AppThemeMode.dark:
        return '目に優しいダークテーマ';
      case AppThemeMode.sage:
        return '落ち着いた緑のテーマ（デフォルト）';
      case AppThemeMode.ocean:
        return '爽やかなブルー系テーマ';
      case AppThemeMode.sunset:
        return '暖かみのあるオレンジ系テーマ';
    }
  }

  IconData get icon {
    switch (this) {
      case AppThemeMode.light:
        return Icons.light_mode;
      case AppThemeMode.dark:
        return Icons.dark_mode;
      case AppThemeMode.sage:
        return Icons.eco;
      case AppThemeMode.ocean:
        return Icons.water;
      case AppThemeMode.sunset:
        return Icons.wb_twilight;
    }
  }

  Color get previewColor {
    switch (this) {
      case AppThemeMode.light:
        return const Color(0xFF6366F1);
      case AppThemeMode.dark:
        return const Color(0xFF1F2937);
      case AppThemeMode.sage:
        return const Color(0xFF5D7A60);
      case AppThemeMode.ocean:
        return const Color(0xFF0EA5E9);
      case AppThemeMode.sunset:
        return const Color(0xFFF97316);
    }
  }
}
