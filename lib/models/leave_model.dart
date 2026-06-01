class LeaveModel {
  final int id;
  final String leaveTypeName;
  final DateTime startDate;
  final DateTime endDate;
  final int daysCount;
  final String reason;
  final int status;  // 0=معلق, 1=موافق, 2=مرفوض
  final DateTime createdAt;
  final String? approverName;
  final int approvalStage;
  final String? attachmentUrl;
  final String? employeeName;

  LeaveModel({
    required this.id,
    required this.leaveTypeName,
    required this.startDate,
    required this.endDate,
    required this.daysCount,
    required this.reason,
    required this.status,
    required this.createdAt,
    this.approverName,
    required this.approvalStage,
    this.attachmentUrl,
    this.employeeName,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> json) {
    return LeaveModel(
      id: json['id'] ?? 0,
      leaveTypeName: json['leaveTypeName'] ?? json['leaveType'] ?? '',
      startDate: DateTime.tryParse(json['startDate'] ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['endDate'] ?? '') ?? DateTime.now(),
      daysCount: json['daysCount'] ?? 0,
      reason: json['reason'] ?? '',
      status: json['status'] ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      approverName: json['approverName'],
      approvalStage: json['approvalStage'] ?? 0,
      attachmentUrl: json['attachmentUrl'],
      employeeName: json['employeeName'],
    );
  }

  String get statusLabel {
    switch (status) {
      case 0: return 'معلق';
      case 1: return 'موافق';
      case 2: return 'مرفوض';
      default: return 'غير محدد';
    }
  }
}

class LeaveTypeModel {
  final int id;
  final String name;
  final bool isPaid;

  LeaveTypeModel({
    required this.id,
    required this.name,
    required this.isPaid,
  });

  factory LeaveTypeModel.fromJson(Map<String, dynamic> json) {
    return LeaveTypeModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      isPaid: json['isPaid'] ?? true,
    );
  }
}
