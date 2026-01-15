import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/stats_repository.dart';
import 'member_provider.dart';
import '../models/member_category.dart';
import '../models/ministry_group.dart';
import '../models/gender.dart';
import '../models/app_mode.dart';
import 'app_mode_provider.dart';
import '../repositories/attendance_repository.dart';
import '../providers/attendance_provider.dart';
import '../models/monthly_report_item.dart';

// 週ごとのレポートデータ
class WeeklyReportData {
  final int weekNumber;
  final List<MonthlyReportItem> items;
  WeeklyReportData(this.weekNumber, this.items);
}

/// リポジトリプロバイダー
final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  final mode = ref.watch(appModeProvider);
  final db = ref.watch(databaseProvider);

  switch (mode) {
    case AppMode.standaloneLocal:
      return LocalStatsRepository(db);
    case AppMode.cloudSync:
      return LocalStatsRepository(db);
  }
});

/// メンバー種別ごとの人数
final memberCountsByCategoryProvider = FutureProvider<Map<MemberCategory, int>>((ref) {
  final repository = ref.watch(statsRepositoryProvider);
  return repository.getMemberCountsByCategory();
});

/// 所属グループごとの人数
final memberCountsByGroupProvider = FutureProvider<Map<MinistryGroup, int>>((ref) {
  final repository = ref.watch(statsRepositoryProvider);
  return repository.getMemberCountsByGroup();
});

/// 性別ごとの人数
final memberCountsByGenderProvider = FutureProvider<Map<Gender, int>>((ref) {
  final repository = ref.watch(statsRepositoryProvider);
  return repository.getMemberCountsByGender();
});

/// 統計計算期間（月数）: デフォルトは過去3ヶ月
final statsPeriodMonthsProvider = StateProvider<int>((ref) => 3);

/// 集会種別ごとの平均出席数
final averageAttendanceProvider = FutureProvider<Map<int, double>>((ref) async {
  final repository = ref.watch(statsRepositoryProvider);
  final months = ref.watch(statsPeriodMonthsProvider);
  
  final now = DateTime.now();
  final end = now;
  final start = DateTime(now.year, now.month - months, now.day);
  
  return repository.getAverageAttendanceByMeetingType(start, end);
});

/// 指定した年月の統計
final monthlyStatsProvider = FutureProvider.family<Map<int, Map<String, dynamic>>, ({int year, int month})>((ref, arg) {
  final repository = ref.watch(statsRepositoryProvider);
  return repository.getAttendanceStatsByMonth(arg.year, arg.month);
});

/// 特定の集会の詳細内訳
final attendanceBreakdownProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, recordId) {
  final repository = ref.watch(statsRepositoryProvider);
  return repository.getAttendanceBreakdown(recordId);
});

/// 月次詳細レポートプロバイダー
final monthlyReportProvider = FutureProvider.family<List<WeeklyReportData>, ({int year, int month})>((ref, arg) async {
  final repository = ref.watch(attendanceRepositoryProvider);
  final items = await repository.getMonthlyReportData(arg.year, arg.month);
  
  if (items.isEmpty) return [];

  final firstDate = DateTime(arg.year, arg.month, 1);
  final weekdayOfFirst = firstDate.weekday; // Mon=1..Sun=7
  // 月曜始まりの週番号計算用オフセット
  // 1日がMon(1)ならオフセット0、Sun(7)ならオフセット6
  final offset = weekdayOfFirst - 1;

  int getWeekNum(DateTime d) {
    return ((d.day + offset - 1) / 7).floor() + 1;
  }

  // 週ごとにグルーピング
  final Map<int, List<MonthlyReportItem>> grouped = {};
  for (final item in items) {
    final week = getWeekNum(item.date);
    if (!grouped.containsKey(week)) {
      grouped[week] = [];
    }
    grouped[week]!.add(item);
  }

  // List<WeeklyReportData> に変換してソート
  final reportData = grouped.entries.map((e) => WeeklyReportData(e.key, e.value)).toList()
    ..sort((a, b) => a.weekNumber.compareTo(b.weekNumber));

  return reportData;
});
