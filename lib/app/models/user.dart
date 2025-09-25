// lib/app/models/user.dart
class User {
  final int empId;
  final String nip;
  final String role;

  User({required this.empId, required this.nip, required this.role});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      empId: json['emp_id'],
      nip: json['nip'],
      role: json['role'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'emp_id': empId,
      'nip': nip,
      'role': role,
    };
  }
}
