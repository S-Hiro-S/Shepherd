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
import '../providers/meeting_type_provider.dart';
import '../models/monthly_report_item.dart';

// 週ごとのレポートデータ
class WeeklyReportData {
  final int weekNumber;
  final List<MonthlyReportItem> items;
  WeeklyReportData(this.weekNumber, this.items);
}

// グラフ表示用のトレンドデータ
class AttendanceTrendData {
  final String label; // X軸ラベル (第1週, 1月など)
  final Map<int, double> attendanceByMeetingType; // meetingTypeId -> 人数
  AttendanceTrendData(this.label, this.attendanceByMeetingType);
}

// マトリクス表示用のデータ
class MatrixReportData {
  final int meetingTypeId;
  final String meetingName;
  final Map<int, int> weeklyCounts; // 週番号 -> 合計人数
  final double average;

  MatrixReportData({
    required this.meetingTypeId,
    required this.meetingName,
    required this.weeklyCounts,
    required this.average,
  });
}

/// リポジトリプロバイダー
final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  final mode = ref.watch(appModeProvider);
  final db = ref.watch(databaseProvider);

  switch (mode) {
    case AppMode.unconfigured:
    case AppMode.standaloneLocal:
    case AppMode.googleDriveSync:
      return LocalStatsRepository(db);
    case AppMode.cloudSync:
      return LocalStatsRepository(db);
  }
});

/// メンバー種別ごとの人数
final memberCountsByCategoryProvider = FutureProvider<Map<MemberCategory?, int>>((ref) {
  final repository = ref.watch(statsRepositoryProvider);
  return repository.getMemberCountsByCategory();
});

/// 別帳簿メンバーの種別ごとの人数
final separateListMemberCountsByCategoryProvider = FutureProvider<Map<MemberCategory?, int>>((ref) {
  final repository = ref.watch(statsRepositoryProvider);
  return repository.getSeparateListMemberCountsByCategory();
});

/// 所属グループごとの人数
final memberCountsByGroupProvider = FutureProvider<Map<MinistryGroup?, int>>((ref) {
  final repository = ref.watch(statsRepositoryProvider);
  return repository.getMemberCountsByGroup();
});

/// 性別ごとの人数
final memberCountsByGenderProvider = FutureProvider<Map<Gender?, int>>((ref) {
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

/// 出席トレンドデータプロバイダー (グラフ用)
final attendanceTrendProvider = FutureProvider.family<List<AttendanceTrendData>, ({int year, int month})>((ref, arg) async {
  final repository = ref.watch(attendanceRepositoryProvider);
  final items = await repository.getMonthlyReportData(arg.year, arg.month);
  
  if (items.isEmpty) return [];

  final List<AttendanceTrendData> trendData = [];

  if (arg.month != 0) {
    // 特定の月の週次トレンド
    final firstDate = DateTime(arg.year, arg.month, 1);
    final offset = firstDate.weekday - 1;

    int getWeekNum(DateTime d) {
      return ((d.day + offset - 1) / 7).floor() + 1;
    }

    final Map<int, Map<int, List<double>>> weekToMeetingValues = {};
    
    for (final item in items) {
      if (item.isSpecialEvent) continue; // 特別集会を除外
      final week = getWeekNum(item.date);
      weekToMeetingValues.putIfAbsent(week, () => {});
      
      weekToMeetingValues[week]!.putIfAbsent(item.meetingTypeId, () => []).add(item.totalCount.toDouble());
    }

    // itemsから直接meetingTypeIdを特定できるようになったため、名前によるマッチングは不要
    final sortedWeeks = weekToMeetingValues.keys.toList()..sort();

    for (final week in sortedWeeks) {
      final Map<int, double> meetingAverages = {};
      weekToMeetingValues[week]!.forEach((typeId, values) {
        meetingAverages[typeId] = values.fold<double>(0, (p, c) => p + c) / values.length;
      });
      trendData.add(AttendanceTrendData('第$week週', meetingAverages));
    }
  } else {
    // 全期間の月次トレンド
    for (int m = 1; m <= 12; m++) {
      final monthlyItems = items.where((i) => i.date.month == m);
      if (monthlyItems.isEmpty) {
        trendData.add(AttendanceTrendData('$m月', {}));
        continue;
      }

      final Map<int, List<double>> meetingValues = {};
      
      for (final item in monthlyItems) {
        if (item.isSpecialEvent) continue; // 特別集会を除外
        meetingValues.putIfAbsent(item.meetingTypeId, () => []).add(item.totalCount.toDouble());
      }

      final Map<int, double> averages = {};
      meetingValues.forEach((typeId, values) {
        averages[typeId] = values.fold<double>(0, (p, c) => p + c) / values.length;
      });
      trendData.add(AttendanceTrendData('$m月', averages));
    }
  }

  return trendData;
});

/// 月次マトリクスレポートプロバイダー
final monthlyMatrixReportProvider = FutureProvider.family<List<MatrixReportData>, ({int year, int month})>((ref, arg) async {
  final repository = ref.watch(attendanceRepositoryProvider);
  final items = await repository.getMonthlyReportData(arg.year, arg.month);
  
  if (items.isEmpty) return [];

  final firstDate = DateTime(arg.year, arg.month, 1);
  final offset = firstDate.weekday - 1;

  int getWeekNum(DateTime d) {
    return ((d.day + offset - 1) / 7).floor() + 1;
  }

  // meetingTypeId -> List<MonthlyReportItem>
  final Map<int, List<MonthlyReportItem>> groupedByMeeting = {};
  
  for (final item in items) {
    if (item.isSpecialEvent) continue; // 特別集会を除外
    if (!groupedByMeeting.containsKey(item.meetingTypeId)) {
      groupedByMeeting[item.meetingTypeId] = [];
    }
    groupedByMeeting[item.meetingTypeId]!.add(item);
  }

  // List<MatrixReportData> に変換
  final List<MatrixReportData> matrixData = [];
  
  for (final entry in groupedByMeeting.entries) {
    final typeId = entry.key;
    final meetingItems = entry.value;
    if (meetingItems.isEmpty) continue;
    
    final meetingName = meetingItems.first.meetingName;
    final Map<int, int> weeklyCounts = {};
    
    // 週ごとの合計を計算
    for (final item in meetingItems) {
      final week = getWeekNum(item.date);
      weeklyCounts[week] = (weeklyCounts[week] ?? 0) + item.totalCount;
    }
    
    // 平均を計算 (合計 / 開催回数)
    // 週に複数回ある場合は「第1週の合計」としていいのか、それとも「開催回数」で割るのか
    // ユーザー要望「平均」
    // とりあえず週ごとの値の単純平均をとるか、全合計を開催回数で割るか。
    // 「月別集会報告」のコンテキストでは全期間の平均出席人数が一般的
    final total = meetingItems.fold(0, (sum, item) => sum + item.totalCount);
    final count = meetingItems.length;
    final average = count > 0 ? total / count : 0.0;
    
    matrixData.add(MatrixReportData(
      meetingTypeId: typeId,
      meetingName: meetingName,
      weeklyCounts: weeklyCounts,
      average: average,
    ));
  }
  
  // ソート (ID順などで安定させる)
  matrixData.sort((a, b) => a.meetingTypeId.compareTo(b.meetingTypeId));

  return matrixData;
});

/// 月次特別集会レポートプロバイダー
final monthlySpecialEventsReportProvider = FutureProvider.family<List<MonthlyReportItem>, ({int year, int month})>((ref, arg) async {
  final repository = ref.watch(attendanceRepositoryProvider);
  final items = await repository.getMonthlyReportData(arg.year, arg.month);
  
  if (items.isEmpty) return [];

  // 特別集会のみ抽出し、日付順にソート
  final specialEvents = items.where((i) => i.isSpecialEvent).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
    
  return specialEvents;
});
