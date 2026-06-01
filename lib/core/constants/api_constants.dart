/// ======================================================
/// api_constants.dart
/// لتغيير عنوان الـ API — غيّر فقط [baseUrl] هنا
/// ======================================================
class ApiConstants {
  // ─── عنوان الـ API الأساسي ───────────────────────────
  // محاكي أندرويد   : http://10.0.2.2:PORT
  // جهاز حقيقي LAN : http://192.168.X.X:PORT
  // إنتاج           : https://api.mosheer.com
  static const String baseUrl = 'http://10.239.173.224:5000';

  // ─── Endpoints ──────────────────────────────────────
  // Auth
  static const String login = '$baseUrl/api/auth/login';
  static const String me = '$baseUrl/api/auth/me';
  static const String changePassword = '$baseUrl/api/auth/change-password';

  // Dashboard
  static const String dashboardStats = '$baseUrl/api/dashboard/stats';

  // Attendance
  static const String checkIn = '$baseUrl/api/attendance/checkin';
  static const String checkOut = '$baseUrl/api/attendance/checkout';
  static const String todayStatus = '$baseUrl/api/attendance/today-status';
  static const String myAttendance = '$baseUrl/api/attendance/my';

  // Leaves
  static const String myLeaves = '$baseUrl/api/leaves/my';
  static const String createLeave = '$baseUrl/api/leaves';
  static const String leaveBalance = '$baseUrl/api/leaves/balance';
  static const String leaveTypes = '$baseUrl/api/leaves/types';

  // Payrolls
  static const String myPayrolls = '$baseUrl/api/payrolls/my';

  // Requests
  static const String myRequests = '$baseUrl/api/requests/my';
  static const String createRequest = '$baseUrl/api/requests';
  static const String requestTypes = '$baseUrl/api/requests/types';
  static const String allRequests = '$baseUrl/api/requests';

  // Approvals (Managers/HR)
  static const String allLeaves = '$baseUrl/api/leaves';
  static String approveRequest(int id) => '$baseUrl/api/requests/$id/approve';
  static String rejectRequest(int id) => '$baseUrl/api/requests/$id/reject';
  static String approveLeave(int id) => '$baseUrl/api/leaves/$id/approve';
  static String rejectLeave(int id) => '$baseUrl/api/leaves/$id/reject';

  // Appraisals
  static const String myAppraisals = '$baseUrl/api/appraisals/my';
}
