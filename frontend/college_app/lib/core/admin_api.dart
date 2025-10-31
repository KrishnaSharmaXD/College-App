import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';
import '../models/course_model.dart';

import 'storage.dart';
import 'api.dart'; // For refresh endpoint and AuthResponse

class AdminApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  final StorageService _storageService = StorageService();
  final ApiService _apiService = ApiService();

  Future<String?> _getValidAccessToken() async {
    String? token = await _storageService.getToken();
    // Optionally: Implement JWT expiry check here
    return token;
  }

  Future<String?> _refreshAccessToken() async {
    String? refreshToken = await _storageService.getRefreshToken();
    if (refreshToken == null) return null;
    try {
      final authResponse = await _apiService.refreshToken(refreshToken);
      await _storageService.saveTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );
      return authResponse.accessToken;
    } catch (e) {
      await _storageService.clearAll();
      return null;
    }
  }

  Future<Map<String, String>> _authHeaders() async {
    String? token = await _getValidAccessToken();
    if (token == null) throw Exception('No auth token found');
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<http.Response> _retryWithRefresh(Future<http.Response> Function(String token) request) async {
    String? token = await _getValidAccessToken();
    http.Response response = await request(token!);
    if (response.statusCode == 401) {
      token = await _refreshAccessToken();
      if (token != null) {
        response = await request(token);
      } else {
        throw Exception('Authentication expired. Please login again.');
      }
    }
    return response;
  }

  //======================== USER MANAGEMENT =======================

  Future<User> createUser({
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
    final body = json.encode({
      'email': email,
      'password': password,
      'full_name': fullName,
      'role': role,
      'enrollment_number': enrollmentNumber,
      'phone_number': phoneNumber,
      'course': course,
      'year': year,
      'semester': semester,
      'attendance_theory': attendanceTheory,
      'attendance_lab': attendanceLab,
      'fee_status': feeStatus,
      'overall_cpi': overallCpi,
    });
    try {
      final response = await _retryWithRefresh((token) => http.post(
        Uri.parse('$baseUrl/api/admin/users'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: body,
      ));
      if (response.statusCode == 201) {
        return User.fromJson(json.decode(response.body));
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to create user');
      }
    } on SocketException {
      throw Exception('No internet connection');
    }
  }

  Future<List<User>> getAllUsers({String? role}) async {
    final response = await _retryWithRefresh((token) => http.get(
      Uri.parse(role == null
        ? '$baseUrl/api/admin/users'
        : '$baseUrl/api/admin/users?role=$role'),
      headers: {'Authorization': 'Bearer $token'},
    ));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => User.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch users: ${response.body}');
    }
  }

  Future<void> deleteUser(int userId) async {
    final response = await _retryWithRefresh((token) => http.delete(
      Uri.parse('$baseUrl/api/admin/users/$userId'),
      headers: {'Authorization': 'Bearer $token'},
    ));
    if (response.statusCode != 204) {
      throw Exception('Failed to delete user: ${response.body}');
    }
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
    final body = json.encode({
      'email': email,
      'full_name': fullName,
      'role': role,
      'enrollment_number': enrollmentNumber,
      'phone_number': phoneNumber,
      'course': course,
      'year': year,
      'semester': semester,
      'attendance_theory': attendanceTheory,
      'attendance_lab': attendanceLab,
      'fee_status': feeStatus,
      'overall_cpi': overallCpi,
      'password': password,
    });
    final response = await _retryWithRefresh((token) => http.put(
      Uri.parse('$baseUrl/api/admin/users/$userId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: body,
    ));
    if (response.statusCode == 200) {
      return User.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update user: ${response.body}');
    }
  }

  //======================== COURSE MANAGEMENT =======================

  Future<List<Course>> getAllCourses() async {
    final response = await _retryWithRefresh((token) => http.get(
      Uri.parse('$baseUrl/api/admin/courses'),
      headers: {'Authorization': 'Bearer $token'},
    ));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Course.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch courses: ${response.body}');
    }
  }

  Future<void> createCourse(Course course) async {
  final response = await _retryWithRefresh((token) => http.post(
    Uri.parse('$baseUrl/api/admin/courses'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: json.encode(course.toJson()),
  ));

  if (response.statusCode != 200) {
    try {
      final err = json.decode(response.body);
      throw Exception(err['detail'] ?? 'Course creation failed');
    } catch (_) {
      throw Exception('Course creation failed');
    }
  }

  // DO NOT throw anything or return error here if code reaches here (success)!
}


}
