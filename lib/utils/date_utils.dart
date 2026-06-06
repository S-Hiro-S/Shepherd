import 'package:intl/intl.dart';

class DateUtils {
  /// 和暦を取得する
  static String getJapaneseEra(DateTime date) {
    if (date.isAfter(DateTime(2019, 4, 30))) {
      final year = date.year - 2019 + 1;
      final yearStr = year == 1 ? '元' : '$year';
      return '令和$yearStr';
    } else if (date.isAfter(DateTime(1989, 1, 7))) {
      final year = date.year - 1989 + 1;
      final yearStr = year == 1 ? '元' : '$year';
      return '平成$yearStr';
    } else if (date.isAfter(DateTime(1926, 12, 24))) {
      final year = date.year - 1926 + 1;
      final yearStr = year == 1 ? '元' : '$year';
      return '昭和$yearStr';
    } else if (date.isAfter(DateTime(1912, 7, 29))) {
      final year = date.year - 1912 + 1;
      final yearStr = year == 1 ? '元' : '$year';
      return '大正$yearStr';
    } else if (date.isAfter(DateTime(1868, 1, 24))) {
      final year = date.year - 1868 + 1;
      final yearStr = year == 1 ? '元' : '$year';
      return '明治$yearStr';
    }
    return '';
  }

  /// 「2026(令和8)年」のような形式でフォーマットする
  static String formatWithJapaneseEra(DateTime date, {bool includeDay = true}) {
    final era = getJapaneseEra(date);
    if (era.isEmpty) {
      return includeDay 
          ? DateFormat('yyyy/MM/dd').format(date) 
          : DateFormat('yyyy/MM').format(date);
    }
    
    if (includeDay) {
      return '${date.year}($era)年${date.month}月${date.day}日';
    } else {
      return '${date.year}($era)年${date.month}月';
    }
  }

  /// 年齢を計算する
  static int calculateAge(DateTime birthDate, DateTime targetDate) {
    int age = targetDate.year - birthDate.year;
    if (targetDate.month < birthDate.month ||
        (targetDate.month == birthDate.month && targetDate.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  /// 「1950(昭和25)年」のような年のみの形式でフォーマットする
  static String formatWithJapaneseEraYearOnly(DateTime date) {
    final era = getJapaneseEra(date);
    if (era.isEmpty) {
      return '${date.year}年';
    }
    return '${date.year}($era)年';
  }
}
