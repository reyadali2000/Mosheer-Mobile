class AttendanceModel {
  final int id;
  final DateTime date;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String? status;      // حاضر، غائب، متأخر
  final int? lateMinutes;
  final double? workHours;
  final String? notes;

  AttendanceModel({
    required this.id,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    this.status,
    this.lateMinutes,
    this.workHours,
    this.notes,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    final date = DateTime.tryParse(json['date'] ?? '') ?? DateTime.now();
    
    // معالجة الـ TimeSpan القادم من السيرفر بصيغة "HH:mm:ss"
    DateTime? parseTime(String? timeStr) {
      if (timeStr == null || timeStr.isEmpty) return null;
      try {
        final parts = timeStr.split(':');
        if (parts.length >= 2) {
          final hours = int.parse(parts[0]);
          final minutes = int.parse(parts[1]);
          final seconds = parts.length > 2 ? int.parse(parts[2].split('.')[0]) : 0;
          return DateTime(date.year, date.month, date.day, hours, minutes, seconds);
        }
      } catch (e) {
        print('Error parsing time span: $e');
      }
      return null;
    }

    return AttendanceModel(
      id: json['id'] ?? 0,
      date: date,
      checkInTime: parseTime(json['checkIn']),
      checkOutTime: parseTime(json['checkOut']),
      status: _mapStatus(json['status']),
      lateMinutes: json['lateMinutes'],
      workHours: (json['workHours'] as num?)?.toDouble(),
      notes: json['notes'],
    );
  }

  static String? _mapStatus(int? status) {
    if (status == null) return null;
    switch (status) {
      case 1: return 'حاضر';
      case 2: return 'غائب';
      case 3: return 'متأخر';
      default: return 'غير معروف';
    }
  }

  bool get isCheckedIn => checkInTime != null;
  bool get isCheckedOut => checkOutTime != null;
}

class TodayStatusModel {
  final bool isCheckedIn;
  final bool isCheckedOut;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String? status;
  final int? lateMinutes;

  TodayStatusModel({
    required this.isCheckedIn,
    required this.isCheckedOut,
    this.checkInTime,
    this.checkOutTime,
    this.status,
    this.lateMinutes,
  });

  factory TodayStatusModel.fromJson(Map<String, dynamic> json) {
    // الباك إند يرسل AttendanceDto مباشرة لـ TodayStatus
    final model = AttendanceModel.fromJson(json);
    return TodayStatusModel(
      isCheckedIn: model.isCheckedIn,
      isCheckedOut: model.isCheckedOut,
      checkInTime: model.checkInTime,
      checkOutTime: model.checkOutTime,
      status: model.status,
      lateMinutes: model.lateMinutes,
    );
  }
}
