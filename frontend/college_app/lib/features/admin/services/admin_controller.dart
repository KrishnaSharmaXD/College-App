import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user_model.dart';
import '../../../models/course_model.dart';
import 'admin_repository.dart';

// Status for async action state
enum AdminActionStatus { idle, loading, success, error }

// Updated state: holds users AND courses
class AdminState {
  final AdminActionStatus status;
  final String? errorMessage;
  final List<User>? users;
  final List<Course>? courses;
  AdminState({
    this.status = AdminActionStatus.idle,
    this.errorMessage,
    this.users,
    this.courses,
  });
  AdminState copyWith({
    AdminActionStatus? status,
    String? errorMessage,
    List<User>? users,
    List<Course>? courses,
  }) {
    return AdminState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      users: users ?? this.users,
      courses: courses ?? this.courses,
    );
  }
}

class AdminController extends StateNotifier<AdminState> {
  final AdminRepository _adminRepository;
  AdminController(this._adminRepository) : super(AdminState());

  // USER MANAGEMENT =================
  Future<bool> createUser({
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
    state = state.copyWith(status: AdminActionStatus.loading);
    try {
      await _adminRepository.createUser(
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
      await getAllUsers();
      state = state.copyWith(status: AdminActionStatus.success, errorMessage: null);
      return true;
    } catch (e) {
      String msg = e.toString().replaceAll('Exception: ', '');
      try {
        final decoded = json.decode(msg);
        if (decoded is Map && decoded.containsKey('detail')) {
          msg = decoded['detail'];
        }
      } catch (_) {}
      state = state.copyWith(
        status: AdminActionStatus.error,
        errorMessage: msg,
      );
      return false;
    }
  }

  Future<bool> updateUser({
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
    state = state.copyWith(status: AdminActionStatus.loading);
    try {
      final updatedUser = await _adminRepository.updateUser(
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
      final updatedUsers = state.users?.map((user) {
        return user.id == userId ? updatedUser : user;
      }).toList();
      state = state.copyWith(
        status: AdminActionStatus.success,
        users: updatedUsers,
        errorMessage: null,
      );
      return true;
    } catch (e) {
      String msg = e.toString().replaceAll('Exception: ', '');
      try {
        final decoded = json.decode(msg);
        if (decoded is Map && decoded.containsKey('detail')) {
          msg = decoded['detail'];
        }
      } catch (_) {}
      state = state.copyWith(
        status: AdminActionStatus.error,
        errorMessage: msg,
      );
      return false;
    }
  }

  Future<void> getAllUsers({String? role}) async {
    state = state.copyWith(status: AdminActionStatus.loading);
    try {
      final users = await _adminRepository.getAllUsers(role: role);
      state = state.copyWith(
        status: AdminActionStatus.success,
        users: users,
        errorMessage: null,
      );
    } catch (e) {
      String msg = e.toString().replaceAll('Exception: ', '');
      try {
        final decoded = json.decode(msg);
        if (decoded is Map && decoded.containsKey('detail')) {
          msg = decoded['detail'];
        }
      } catch (_) {}
      state = state.copyWith(
        status: AdminActionStatus.error,
        errorMessage: msg,
      );
    }
  }

  Future<bool> deleteUser(int userId) async {
    state = state.copyWith(status: AdminActionStatus.loading);
    try {
      await _adminRepository.deleteUser(userId);
      final updatedUsers = state.users?.where((user) => user.id != userId).toList();
      state = state.copyWith(
        status: AdminActionStatus.success,
        users: updatedUsers,
        errorMessage: null,
      );
      return true;
    } catch (e) {
      String msg = e.toString().replaceAll('Exception: ', '');
      try {
        final decoded = json.decode(msg);
        if (decoded is Map && decoded.containsKey('detail')) {
          msg = decoded['detail'];
        }
      } catch (_) {}
      state = state.copyWith(
        status: AdminActionStatus.error,
        errorMessage: msg,
      );
      return false;
    }
  }

  // COURSE MANAGEMENT ================
  Future<void> getAllCourses() async {
    state = state.copyWith(status: AdminActionStatus.loading);
    try {
      final courses = await _adminRepository.getAllCourses();
      state = state.copyWith(
        status: AdminActionStatus.success,
        courses: courses,
        errorMessage: null,
      );
    } catch (e) {
      String msg = e.toString().replaceAll('Exception: ', '');
      try {
        final decoded = json.decode(msg);
        if (decoded is Map && decoded.containsKey('detail')) {
          msg = decoded['detail'];
        }
      } catch (_) {}
      state = state.copyWith(
        status: AdminActionStatus.error,
        errorMessage: msg,
      );
    }
  }

  Future<bool> createCourse(Course course) async {
    state = state.copyWith(status: AdminActionStatus.loading);
    try {
      await _adminRepository.createCourse(course);
      await getAllCourses();
      state = state.copyWith(status: AdminActionStatus.success, errorMessage: null);
      return true;
    } catch (e) {
      String msg = e.toString().replaceAll('Exception: ', '');
      try {
        final decoded = json.decode(msg);
        if (decoded is Map && decoded.containsKey('detail')) {
          msg = decoded['detail'];
        }
      } catch (_) {}
      state = state.copyWith(
        status: AdminActionStatus.error,
        errorMessage: msg,
      );
      return false;
    }
  }

  void resetState() {
    state = AdminState();
  }
}
