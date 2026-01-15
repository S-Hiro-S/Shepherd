class MonthlyReportItem {
  final DateTime date;
  final String meetingName;
  final int adultCount;
  final int childCount;
  final int totalCount;
  final int? offeringAmount;
  final String? note;

  MonthlyReportItem({
    required this.date,
    required this.meetingName,
    required this.adultCount,
    required this.childCount,
    required this.totalCount,
    this.offeringAmount,
    this.note,
  });
}
