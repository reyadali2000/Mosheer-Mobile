class AppraisalModel {
  final String id;
  final String employeeId;
  final String employeeName;
  final String period;
  final int rating;
  final String goals;
  final String feedback;
  final DateTime createdAt;

  AppraisalModel({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.period,
    required this.rating,
    required this.goals,
    required this.feedback,
    required this.createdAt,
  });

  factory AppraisalModel.fromJson(Map<String, dynamic> json) {
    return AppraisalModel(
      id: json['id'].toString(),
      employeeId: json['employeeId'].toString(),
      employeeName: json['employeeName'] ?? 'Unknown',
      period: json['period'] ?? '',
      rating: json['rating'] ?? 0,
      goals: json['goals'] ?? '',
      feedback: json['feedback'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
