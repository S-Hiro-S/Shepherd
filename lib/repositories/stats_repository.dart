import '../database/app_database.dart';
import '../models/member_category.dart';
import '../models/ministry_group.dart';
import '../models/gender.dart';
import '../models/attendance_method.dart';
import '../models/member_attendance_history.dart';

abstract class StatsRepository {
  Future<Map<MemberCategory?, int>> getMemberCountsByCategory();
  Future<Map<MemberCategory?, int>> getSeparateListMemberCountsByCategory();
  Future<Map<MinistryGroup?, int>> getMemberCountsByGroup();
  Future<Map<Gender?, int>> getMemberCountsByGender();
  Future<Map<String, int>> getMemberCountsByGeneration();
  Future<Map<int, Map<String, dynamic>>> getAttendanceStatsByMonth(int year, int month);
  Future<Map<String, dynamic>> getAttendanceBreakdown(int recordId);
  Future<Map<int, double>> getAverageAttendanceByMeetingType(DateTime start, DateTime end, {List<AttendanceMethod>? allowedMethods});
  Future<List<MemberAttendanceHistoryItem>> getMemberAttendanceHistory(int memberId);
}

class LocalStatsRepository implements StatsRepository {
  final AppDatabase _db;
  LocalStatsRepository(this._db);

  @override
  Future<Map<MemberCategory?, int>> getMemberCountsByCategory() => _db.getMemberCountsByCategory();

  @override
  Future<Map<MemberCategory?, int>> getSeparateListMemberCountsByCategory() => _db.getSeparateListMemberCountsByCategory();

  @override
  Future<Map<MinistryGroup?, int>> getMemberCountsByGroup() => _db.getMemberCountsByGroup();

  @override
  Future<Map<Gender?, int>> getMemberCountsByGender() => _db.getMemberCountsByGender();

  @override
  Future<Map<String, int>> getMemberCountsByGeneration() => _db.getMemberCountsByGeneration();

  @override
  Future<Map<int, Map<String, dynamic>>> getAttendanceStatsByMonth(int year, int month) =>
      _db.getAttendanceStatsByMonth(year, month);

  @override
  Future<Map<String, dynamic>> getAttendanceBreakdown(int recordId) =>
      _db.getAttendanceBreakdown(recordId);

  @override
  Future<Map<int, double>> getAverageAttendanceByMeetingType(DateTime start, DateTime end, {List<AttendanceMethod>? allowedMethods}) =>
      _db.getAverageAttendanceByMeetingType(start, end, allowedMethods: allowedMethods);

  @override
  Future<List<MemberAttendanceHistoryItem>> getMemberAttendanceHistory(int memberId) =>
      _db.getMemberAttendanceHistory(memberId);
}
