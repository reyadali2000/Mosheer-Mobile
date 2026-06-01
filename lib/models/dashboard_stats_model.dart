class DashboardStatsModel {
  final double leaveBalance;
  final int monthAttendanceCount;
  final int pendingRequestsCount;
  final double lastSalary;

  DashboardStatsModel({
    required this.leaveBalance,
    required this.monthAttendanceCount,
    required this.pendingRequestsCount,
    required this.lastSalary,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      leaveBalance: (json['leaveBalance'] ?? 0).toDouble(),
      monthAttendanceCount: json['monthAttendanceCount'] ?? 0,
      pendingRequestsCount: json['pendingRequestsCount'] ?? 0,
      lastSalary: (json['lastSalary'] ?? 0).toDouble(),
    );
  }
}
