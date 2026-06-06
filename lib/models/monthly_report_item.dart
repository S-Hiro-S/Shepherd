class MonthlyReportItem {
  final int attendanceId;
  final bool isSpecialEvent;
  final int meetingTypeId;
  final DateTime date;
  final String meetingName;
  final String? specialEventName;
  final int adultCount;
  final int childCount;
  final int totalCount;
  final int? offeringAmount;
  final String? note;

  MonthlyReportItem({
    required this.attendanceId,
    required this.isSpecialEvent,
    required this.meetingTypeId,
    required this.date,
    required this.meetingName,
    this.specialEventName,
    required this.adultCount,
    required this.childCount,
    required this.totalCount,
    this.offeringAmount,
    this.note,
  });
}
