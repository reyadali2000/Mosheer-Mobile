class UserModel {
  final int id;
  final String username;
  final String role;
  final int employeeId;
  final String fullName;
  final String? email;
  final String? phone;
  final String? department;
  final String? jobTitle;
  final bool isActive;

  UserModel({
    required this.id,
    required this.username,
    required this.role,
    required this.employeeId,
    required this.fullName,
    this.email,
    this.phone,
    this.department,
    this.jobTitle,
    required this.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      role: json['role'] ?? '',
      employeeId: json['employeeId'] ?? 0,
      fullName: json['fullName'] ?? '',
      email: json['email'],
      phone: json['phone'],
      department: json['department'],
      jobTitle: json['jobTitle'],
      isActive: json['isActive'] ?? true,
    );
  }

  String get roleLabel {
    switch (role) {
      case 'Admin':    return 'مدير النظام';
      case 'HR':       return 'موارد بشرية';
      case 'Manager':  return 'مدير';
      case 'Employee': return 'موظف';
      default:         return role;
    }
  }
}

class LoginResponseModel {
  final String token;
  final int userId;
  final int employeeId;
  final String role;
  final String username;
  final String fullName;

  LoginResponseModel({
    required this.token,
    required this.userId,
    required this.employeeId,
    required this.role,
    required this.username,
    required this.fullName,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      token: json['token'] ?? '',
      userId: json['userId'] ?? 0,
      employeeId: json['employeeId'] ?? 0,
      role: json['role'] ?? '',
      username: json['username'] ?? '',
      fullName: json['fullName'] ?? '',
    );
  }
}
