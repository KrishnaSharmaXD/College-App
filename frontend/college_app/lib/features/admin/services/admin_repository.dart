import '../../../core/admin_api.dart';
import '../../../models/user_model.dart';
import '../../../models/course_model.dart';

class AdminRepository {
  final AdminApiService _adminApiService = AdminApiService();

  // ========== USER MANAGEMENT ==========
  Future createUser({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? enrollmentNumber,
    String? phoneNumber,
    String? course,
    int? year,
    int? semester,
    double? attendanceTheory,
    double? attendanceLab,
    String? feeStatus,
    double? overallCpi,
  }) async {
    await _adminApiService.createUser(
      email: email,
      password: password,
      fullName: fullName,
      role: role,
      enrollmentNumber: enrollmentNumber,
      phoneNumber: phoneNumber,
      course: course,
      year: year,
      semester: semester,
      attendanceTheory: attendanceTheory,
      attendanceLab: attendanceLab,
      feeStatus: feeStatus,
      overallCpi: overallCpi,
    );
  }

  Future<List<User>> getAllUsers({String? role}) async {
    return await _adminApiService.getAllUsers(role: role);
  }

  Future deleteUser(int userId) async {
    await _adminApiService.deleteUser(userId);
  }

  Future<User> updateUser({
    required int userId,
    required String email,
    required String fullName,
    required String role,
    String? enrollmentNumber,
    String? phoneNumber,
    String? course,
    int? year,
    int? semester,
    double? attendanceTheory,
    double? attendanceLab,
    String? feeStatus,
    double? overallCpi,
    String? password,
  }) async {
    return await _adminApiService.updateUser(
      userId: userId,
      email: email,
      fullName: fullName,
      role: role,
      enrollmentNumber: enrollmentNumber,
      phoneNumber: phoneNumber,
      course: course,
      year: year,
      semester: semester,
      attendanceTheory: attendanceTheory,
      attendanceLab: attendanceLab,
      feeStatus: feeStatus,
      overallCpi: overallCpi,
      password: password,
    );
  }

  // ========== COURSE MANAGEMENT ==========
  Future<List<Course>> getAllCourses() async {
    return await _adminApiService.getAllCourses();
  }

  Future createCourse(Course course) async {
    await _adminApiService.createCourse(course);
  }
}
