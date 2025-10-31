class User {
  final int id;
  final String email;
  final String fullName;
  final String role;
  final String? enrollmentNumber;
  final String? phoneNumber;
  final String? course;
  final int? year;         // <== ADDED
  final int? semester;     // <== ADDED
  final double? attendanceTheory;
  final double? attendanceLab;
  final String? currentResult;
  final String? feeStatus;
  final double? overallCpi;

  User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.enrollmentNumber,
    this.phoneNumber,
    this.course,
    this.year,           // <== ADDED
    this.semester,       // <== ADDED
    this.attendanceTheory,
    this.attendanceLab,
    this.currentResult,
    this.feeStatus,
    this.overallCpi,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      role: json['role'] ?? 'student',
      enrollmentNumber: json['enrollment_number'],
      phoneNumber: json['phone_number'],
      course: json['course'],
      year: json['year'],            // <== ADDED
      semester: json['semester'],    // <== ADDED
      attendanceTheory: json['attendance_theory']?.toDouble(),
      attendanceLab: json['attendance_lab']?.toDouble(),
      currentResult: json['current_result'],
      feeStatus: json['fee_status'],
      overallCpi: json['overall_cpi']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role,
      'enrollment_number': enrollmentNumber,
      'phone_number': phoneNumber,
      'course': course,
      'year': year,              // <== ADDED
      'semester': semester,      // <== ADDED
      'attendance_theory': attendanceTheory,
      'attendance_lab': attendanceLab,
      'current_result': currentResult,
      'fee_status': feeStatus,
      'overall_cpi': overallCpi,
    };
  }
}

// LoginRequest and AuthResponse can remain as they are
class LoginRequest {
  final String username;
  final String password;

  LoginRequest({required this.username, required this.password});

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
    };
  }
}

class AuthResponse {
  final String accessToken;
  final String tokenType;
  AuthResponse({required this.accessToken, required this.tokenType});
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] ?? '',
      tokenType: json['token_type'] ?? 'bearer',
    );
  }
}
