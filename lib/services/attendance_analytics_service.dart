import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../database/app_database.dart';
import '../models/attendance_method.dart';
import '../models/gender.dart';
import '../providers/member_provider.dart'; // for databaseProvider

class AttendanceAnalyticsService {
  final AppDatabase _db;
  AttendanceAnalyticsService(this._db);

  /// 指定された月の集会出席データを分析する
  Future<List<DailyAttendanceStats>> getMonthlyAnalytics(DateTime month, {int? meetingTypeId, int periodMonths = 1}) async {
    final start = DateTime(month.year, month.month - periodMonths + 1, 1);
    final end = DateTime(month.year, month.month + 1, 1);

    // 1. 月内の出席記録一覧を取得
    final records = await (_db.select(_db.attendanceRecords)
      ..where((r) => r.isDeleted.equals(false) & 
                     r.date.isBiggerOrEqualValue(start) & 
                     r.date.isSmallerThanValue(end))
      ..orderBy([(r) => OrderingTerm.asc(r.date)]))
      .get();

    // フィルターがあれば適用
    final targetRecords = meetingTypeId != null 
        ? records.where((r) => r.meetingTypeId == meetingTypeId).toList() 
        : records;

    // 特別集会（isSpecialEvent）を除外（統計画面の通常集会報告と整合性を取るため）
    final filteredRecords = targetRecords.where((r) => r.specialEventName == null || r.specialEventName!.isEmpty).toList();

    final List<DailyAttendanceStats> statsList = [];

    // 2. 各出席記録の詳細（メンバー、ゲスト）を取得して集計
    for (final record in filteredRecords) {
      final members = await _db.getAttendanceMembersForRecord(record.id);
      final guests = await _db.getAttendanceGuests(record.id);

      // 集会名を取得
      final mType = await (_db.select(_db.meetingTypes)..where((t) => t.id.equals(record.meetingTypeId))).getSingleOrNull();
      final meetingName = mType?.name ?? '不明な集会';

      // メンバーデータマッピング（年齢や性別を取得するため）
      final memberIds = members.map((m) => m.memberId).toList();
      final List<Member> memberDetails;
      if (memberIds.isNotEmpty) {
        memberDetails = await (_db.select(_db.members)..where((m) => m.id.isIn(memberIds))).get();
      } else {
        memberDetails = [];
      }
      final memberMap = {for (var m in memberDetails) m.id: m};

      int inPerson = 0;
      int remote = 0;
      int male = 0;
      int female = 0;
      int genderUnknown = 0;

      final Map<String, int> generations = {
        '10代未満': 0,
        '10代': 0,
        '20代': 0,
        '30代': 0,
        '40代': 0,
        '50代': 0,
        '60代': 0,
        '70代': 0,
        '80代以上': 0,
        '未設定': 0,
      };

      // メンバーの集計
      for (final attMember in members) {
        final m = memberMap[attMember.memberId];
        
        // 出席方法の集計
        final method = attMember.method;
        if (method == AttendanceMethod.inPerson) {
          inPerson++;
        } else if (method != null) {
          remote++;
        } else {
          inPerson++; // デフォルトは対面
        }

        // 性別と年齢の集計
        if (m != null) {
          if (m.gender == Gender.male) {
            male++;
          } else if (m.gender == Gender.female) {
            female++;
          } else {
            genderUnknown++;
          }

          if (m.birthDate == null || m.isBirthYearUnknown == true) {
            generations['未設定'] = generations['未設定']! + 1;
          } else {
            final age = _calculateAge(m.birthDate!, record.date);
            final genKey = _getGenerationKey(age);
            generations[genKey] = generations[genKey]! + 1;
          }
        } else {
          genderUnknown++;
          generations['未設定'] = generations['未設定']! + 1;
        }
      }

      // ゲストの集計
      for (final guest in guests) {
        final totalGuestCount = guest.adultMaleCount + guest.adultFemaleCount + guest.childMaleCount + guest.childFemaleCount;
        
        // ゲストはすべて対面（会堂）出席とみなす
        inPerson += totalGuestCount;

        // 性別
        male += (guest.adultMaleCount + guest.childMaleCount);
        female += (guest.adultFemaleCount + guest.childFemaleCount);

        // 年齢層（大人＝30代、子供＝10代未満に簡易分類）
        generations['30代'] = generations['30代']! + (guest.adultMaleCount + guest.adultFemaleCount);
        generations['10代未満'] = generations['10代未満']! + (guest.childMaleCount + guest.childFemaleCount);
      }

      statsList.add(DailyAttendanceStats(
        date: record.date,
        meetingName: meetingName,
        specialEventName: record.specialEventName,
        notes: record.notes ?? record.memo,
        offeringAmount: record.offeringAmount ?? 0,
        inPersonCount: inPerson,
        remoteCount: remote,
        maleCount: male,
        femaleCount: female,
        genderUnknownCount: genderUnknown,
        generationStats: generations,
      ));
    }

    return statsList;
  }

  int _calculateAge(DateTime birthDate, DateTime atDate) {
    int age = atDate.year - birthDate.year;
    if (atDate.month < birthDate.month || (atDate.month == birthDate.month && atDate.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  String _getGenerationKey(int age) {
    if (age < 10) return '10代未満';
    if (age < 20) return '10代';
    if (age < 30) return '20代';
    if (age < 40) return '30代';
    if (age < 50) return '40代';
    if (age < 60) return '50代';
    if (age < 70) return '60代';
    if (age < 80) return '70代';
    return '80代以上';
  }
}

class DailyAttendanceStats {
  final DateTime date;
  final String meetingName;
  final String? specialEventName;
  final String? notes;
  final int offeringAmount;
  final int inPersonCount;
  final int remoteCount;
  final int maleCount;
  final int femaleCount;
  final int genderUnknownCount;
  final Map<String, int> generationStats;

  int get totalCount => inPersonCount + remoteCount;

  DailyAttendanceStats({
    required this.date,
    required this.meetingName,
    this.specialEventName,
    this.notes,
    required this.offeringAmount,
    required this.inPersonCount,
    required this.remoteCount,
    required this.maleCount,
    required this.femaleCount,
    required this.genderUnknownCount,
    required this.generationStats,
  });

  /// JSONシリアライズ対応
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String().substring(0, 10),
      'meetingName': meetingName,
      'specialEventName': specialEventName,
      'notes': notes,
      'offeringAmount': offeringAmount,
      'inPersonCount': inPersonCount,
      'remoteCount': remoteCount,
      'totalCount': totalCount,
      'genderStats': {
        'male': maleCount,
        'female': femaleCount,
        'unknown': genderUnknownCount,
      },
      'generationStats': generationStats,
    };
  }
}

final attendanceAnalyticsServiceProvider = Provider<AttendanceAnalyticsService>((ref) {
  final db = ref.watch(databaseProvider);
  return AttendanceAnalyticsService(db);
});

/// UI用の月次データプロバイダー
final monthlyAnalyticsProvider = FutureProvider.family<List<DailyAttendanceStats>, ({DateTime month, int? meetingTypeId, int periodMonths})>((ref, arg) async {
  final service = ref.watch(attendanceAnalyticsServiceProvider);
  return service.getMonthlyAnalytics(arg.month, meetingTypeId: arg.meetingTypeId, periodMonths: arg.periodMonths);
});
