class RequestModel {
  final int id;
  final String requestType;
  final String description;
  final int status;  // 0=معلق, 1=موافق, 2=مرفوض
  final DateTime createdAt;
  final String? approverName;
  final String? responseNote;
  final int approvalStage;
  final String? attachmentUrl;
  final String? employeeName;

  RequestModel({
    required this.id,
    required this.requestType,
    required this.description,
    required this.status,
    required this.createdAt,
    this.approverName,
    this.responseNote,
    required this.approvalStage,
    this.attachmentUrl,
    this.employeeName,
  });

  factory RequestModel.fromJson(Map<String, dynamic> json) {
    return RequestModel(
      id: json['id'] ?? 0,
      requestType: json['requestType'] ?? json['type'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      approverName: json['approverName'],
      responseNote: json['responseNote'],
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

class RequestTypeModel {
  final int id;
  final String name;

  RequestTypeModel({
    required this.id,
    required this.name,
  });

  factory RequestTypeModel.fromJson(Map<String, dynamic> json) {
    return RequestTypeModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}
