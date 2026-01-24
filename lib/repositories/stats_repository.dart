import '../database/app_database.dart';
import '../models/member_category.dart';
import '../models/ministry_group.dart';
import '../models/gender.dart';

abstract class StatsRepository {
  Future<Map<MemberCategory?, int>> getMemberCountsByCategory();
  Future<Map<MemberCategory?, int>> getSeparateListMemberCountsByCategory();
  Future<Map<MinistryGroup?, int>> getMemberCountsByGroup();
  Future<Map<Gender?, int>> getMemberCountsByGender();
  Future<Map<int, Map<String, dynamic>>> getAttendanceStatsByMonth(int year, int month);
  Future<Map<String, dynamic>> getAttendanceBreakdown(int recordId);
  Future<Map<int, double>> getAverageAttendanceByMeetingType(DateTime start, DateTime end);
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
  Future<Map<int, Map<String, dynamic>>> getAttendanceStatsByMonth(int year, int month) =>
      _db.getAttendanceStatsByMonth(year, month);

  @override
  Future<Map<String, dynamic>> getAttendanceBreakdown(int recordId) =>
      _db.getAttendanceBreakdown(recordId);

  @override
  Future<Map<int, double>> getAverageAttendanceByMeetingType(DateTime start, DateTime end) =>
      _db.getAverageAttendanceByMeetingType(start, end);
}
