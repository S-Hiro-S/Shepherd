import '../database/app_database.dart';
import '../models/attendance_method.dart';
import '../models/monthly_report_item.dart';

abstract class AttendanceRepository {
  Future<AttendanceRecord?> getAttendanceRecord(DateTime date, int meetingTypeId, {String? specialEventName});
  Stream<AttendanceRecord?> watchAttendanceRecord(DateTime date, int meetingTypeId);
  Stream<List<AttendanceRecord>> watchAttendanceRecordsForMonth(DateTime month);
  Future<int> upsertAttendanceRecord(
    DateTime date, 
    int meetingTypeId, 
    Map<int, AttendanceMethod> attendanceMap, 
    {
      String? memo, 
      String? specialEventName, 
      int? offeringAmount, 
      bool updateAttendanceMembers = true,
      bool isSummaryOnly = false,
      int? manualTotalCount,
      int? manualAdultCount,
      int? manualChildCount,
    }
  );
  Future<Map<int, AttendanceMethod>> getAttendanceDetails(int attendanceId);
  Stream<List<int>> watchAttendanceMemberIds(int attendanceId);
  Future<List<AttendanceRecord>> getRecentAttendanceRecords({int limit = 10});
  Future<List<AttendanceRecord>> getThisWeekAttendanceRecords();
  Future<int> getThisWeekTotalAttendance();
  Stream<List<int>> watchMeetingRegulars(int meetingTypeId);
  Future<void> toggleMeetingRegular(int meetingTypeId, int memberId);
  Future<List<MonthlyReportItem>> getMonthlyReportData(int year, int month, {List<AttendanceMethod>? allowedMethods});
  
  // ゲスト関連
  Stream<List<AttendanceGuest>> watchAttendanceGuests(int attendanceId);
  Future<List<AttendanceGuest>> getAttendanceGuests(int attendanceId);
  Future<int> upsertAttendanceGuest(AttendanceGuestsCompanion guest);
  Future<void> deleteAttendanceGuest(int id);
  Future<void> updateAttendanceMeta(int recordId, int newMeetingTypeId, String? newSpecialEventName);
  Future<void> updateAttendanceMemo(int recordId, String? memo);
  Future<void> updateAttendanceOffering(int recordId, int? offeringAmount);
  Future<void> updateAttendanceDate(int recordId, DateTime date);
  Future<void> deleteAttendanceRecord(int recordId);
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
  Future<int> upsertAttendanceRecord(
    DateTime date, 
    int meetingTypeId, 
    Map<int, AttendanceMethod> attendanceMap, 
    {
      String? memo, 
      String? specialEventName, 
      int? offeringAmount, 
      bool updateAttendanceMembers = true,
      bool isSummaryOnly = false,
      int? manualTotalCount,
      int? manualAdultCount,
      int? manualChildCount,
    }
  ) {
    return _db.upsertAttendanceRecord(
        date, 
        meetingTypeId, 
        attendanceMap, 
        memo: memo, 
        specialEventName: specialEventName, 
        offeringAmount: offeringAmount, 
        updateAttendanceMembers: updateAttendanceMembers,
        isSummaryOnly: isSummaryOnly,
        manualTotalCount: manualTotalCount,
        manualAdultCount: manualAdultCount,
        manualChildCount: manualChildCount,
      );
  }

  @override
  Future<void> updateAttendanceMeta(int recordId, int newMeetingTypeId, String? newSpecialEventName) =>
      _db.updateAttendanceMeta(recordId, newMeetingTypeId, newSpecialEventName);

  @override
  Future<void> updateAttendanceMemo(int recordId, String? memo) =>
      _db.updateAttendanceMemo(recordId, memo);

  @override
  Future<void> updateAttendanceOffering(int recordId, int? offeringAmount) =>
      _db.updateAttendanceOffering(recordId, offeringAmount);

  @override
  Future<void> updateAttendanceDate(int recordId, DateTime date) =>
      _db.updateAttendanceDate(recordId, date);

  @override
  Future<void> deleteAttendanceRecord(int recordId) =>
      _db.deleteAttendanceRecord(recordId);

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
  Future<List<MonthlyReportItem>> getMonthlyReportData(int year, int month, {List<AttendanceMethod>? allowedMethods}) =>
      _db.getMonthlyReportData(year, month, allowedMethods: allowedMethods);

  @override
  Stream<List<AttendanceGuest>> watchAttendanceGuests(int attendanceId) =>
      _db.watchAttendanceGuests(attendanceId);

  @override
  Future<List<AttendanceGuest>> getAttendanceGuests(int attendanceId) =>
      _db.getAttendanceGuests(attendanceId);

  @override
  Future<int> upsertAttendanceGuest(AttendanceGuestsCompanion guest) =>
      _db.upsertAttendanceGuest(guest);

  @override
  Future<void> deleteAttendanceGuest(int id) =>
      _db.deleteAttendanceGuest(id);
}
