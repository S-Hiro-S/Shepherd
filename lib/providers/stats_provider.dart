import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'member_provider.dart';
import '../models/member_category.dart';
import '../models/ministry_group.dart';
import '../models/gender.dart';

/// メンバー種別ごとの人数
final memberCountsByCategoryProvider = FutureProvider<Map<MemberCategory, int>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getMemberCountsByCategory();
});

/// 所属グループごとの人数
final memberCountsByGroupProvider = FutureProvider<Map<MinistryGroup, int>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getMemberCountsByGroup();
});

/// 性別ごとの人数
final memberCountsByGenderProvider = FutureProvider<Map<Gender, int>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getMemberCountsByGender();
});

/// 統計計算期間（月数）: デフォルトは過去3ヶ月
final statsPeriodMonthsProvider = StateProvider<int>((ref) => 3);

/// 集会種別ごとの平均出席数
final averageAttendanceProvider = FutureProvider<Map<int, double>>((ref) async {
  final db = ref.watch(databaseProvider);
  final months = ref.watch(statsPeriodMonthsProvider);
  
  final now = DateTime.now();
  final end = now;
  final start = DateTime(now.year, now.month - months, now.day);
  
  return db.getAverageAttendanceByMeetingType(start, end);
});

/// 指定した年月の統計
final monthlyStatsProvider = FutureProvider.family<Map<int, Map<String, dynamic>>, ({int year, int month})>((ref, arg) {
  final db = ref.watch(databaseProvider);
  return db.getAttendanceStatsByMonth(arg.year, arg.month);
});

/// 特定の集会の詳細内訳
final attendanceBreakdownProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, recordId) {
  final db = ref.watch(databaseProvider);
  return db.getAttendanceBreakdown(recordId);
});
