import 'attendance_method.dart';

class MemberAttendanceHistoryItem {
  final int attendanceRecordId;
  final DateTime date;
  final String meetingName;
  final AttendanceMethod method;
  final String? memo;
  final String? specialEventName;

  MemberAttendanceHistoryItem({
    required this.attendanceRecordId,
    required this.date,
    required this.meetingName,
    required this.method,
    this.memo,
    this.specialEventName,
  });
}
