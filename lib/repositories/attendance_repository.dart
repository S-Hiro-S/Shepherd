import '../database/app_database.dart';
import '../models/attendance_method.dart';
import '../models/monthly_report_item.dart';

abstract class AttendanceRepository {
  Future<AttendanceRecord?> getAttendanceRecord(DateTime date, int meetingTypeId, {String? specialEventName});
  Stream<AttendanceRecord?> watchAttendanceRecord(DateTime date, int meetingTypeId);
  Stream<List<AttendanceRecord>> watchAttendanceRecordsForMonth(DateTime month);
  Future<void> upsertAttendanceRecord(
    DateTime date, 
    int meetingTypeId, 
    Map<int, AttendanceMethod> attendanceMap, 
    {String? memo, String? specialEventName, int? offeringAmount, bool updateAttendanceMembers = true}
  );
  Future<Map<int, AttendanceMethod>> getAttendanceDetails(int attendanceId);
  Stream<List<int>> watchAttendanceMemberIds(int attendanceId);
  Future<List<AttendanceRecord>> getRecentAttendanceRecords({int limit = 10});
  Future<List<AttendanceRecord>> getThisWeekAttendanceRecords();
  Future<int> getThisWeekTotalAttendance();
  Stream<List<int>> watchMeetingRegulars(int meetingTypeId);
  Future<void> toggleMeetingRegular(int meetingTypeId, int memberId);
  Future<List<MonthlyReportItem>> getMonthlyReportData(int year, int month);
}

class LocalAttendanceRepository implements AttendanceRepository {
  final AppDatabase _db;
  LocalAttendanceRepository(this._db);

  @override
  Future<AttendanceRecord?> getAttendanceRecord(DateTime date, int meetingTypeId, {String? specialEventName}) =>
      _db.getAttendanceRecord(date, meetingTypeId, specialEventName: specialEventName);

  @override
  Stream<AttendanceRecord?> watchAttendanceRecord(DateTime date, int meetingTypeId) =>
      _db.watchAttendanceRecord(date, meetingTypeId);

  @override
  Stream<List<AttendanceRecord>> watchAttendanceRecordsForMonth(DateTime month) =>
      _db.watchAttendanceRecordsForMonth(month);

  @override
  Future<void> upsertAttendanceRecord(
    DateTime date, 
    int meetingTypeId, 
    Map<int, AttendanceMethod> attendanceMap, 
    {String? memo, String? specialEventName, int? offeringAmount, bool updateAttendanceMembers = true}
  ) => _db.upsertAttendanceRecord(date, meetingTypeId, attendanceMap, memo: memo, specialEventName: specialEventName, offeringAmount: offeringAmount, updateAttendanceMembers: updateAttendanceMembers);

  @override
  Future<Map<int, AttendanceMethod>> getAttendanceDetails(int attendanceId) =>
      _db.getAttendanceDetails(attendanceId);

  @override
  Stream<List<int>> watchAttendanceMemberIds(int attendanceId) =>
      _db.watchAttendanceMemberIds(attendanceId);

  @override
  Future<List<AttendanceRecord>> getRecentAttendanceRecords({int limit = 10}) =>
      _db.getRecentAttendanceRecords(limit: limit);

  @override
  Future<List<AttendanceRecord>> getThisWeekAttendanceRecords() =>
      _db.getThisWeekAttendanceRecords();

  @override
  Future<int> getThisWeekTotalAttendance() =>
      _db.getThisWeekTotalAttendance();

  @override
  Stream<List<int>> watchMeetingRegulars(int meetingTypeId) =>
      _db.watchMeetingRegulars(meetingTypeId);

  @override
  Future<void> toggleMeetingRegular(int meetingTypeId, int memberId) =>
      _db.toggleMeetingRegular(meetingTypeId, memberId);

  @override
  Future<List<MonthlyReportItem>> getMonthlyReportData(int year, int month) =>
      _db.getMonthlyReportData(year, month);
}
