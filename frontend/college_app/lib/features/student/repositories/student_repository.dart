import '../../../core/api.dart';
import '../../../models/user_model.dart';
import '../../../core/storage.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class StudentRepository {
  final StorageService _storageService = StorageService();
  static const String baseUrl = 'http://127.0.0.1:8000';

  Future<User> getCurrentStudent() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/users/me'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final userData = json.decode(response.body);
      return User.fromJson(userData);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to get user profile');
    }
  }

  // CLASSROOM APIs
  Future<List<Map<String, dynamic>>> getStudentClassrooms() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/classrooms/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get classrooms');
    }
  }

  Future<Map<String, dynamic>> getClassroomDetails(int classroomId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/classrooms/$classroomId/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get classroom details');
    }
  }

  Future<List<Map<String, dynamic>>> getClassroomSubjects(int classroomId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/classrooms/$classroomId/subjects/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get subjects');
    }
  }

  Future<List<Map<String, dynamic>>> getClassroomCirculars(int classroomId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/classrooms/$classroomId/circulars/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get circulars');
    }
  }

  Future<List<Map<String, dynamic>>> getSubjectContents({
    required int subjectId,
    String? contentType,
  }) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    String url = '$baseUrl/api/subjects/$subjectId/contents/';
    if (contentType != null) {
      url += '?content_type=$contentType';
    }
    final response = await http.get(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get contents');
    }
  }

  // CHAT APIs
  Future<List<Map<String, dynamic>>> getSubjectMessages(int subjectId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/subjects/$subjectId/messages/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get messages');
    }
  }

  Future<Map<String, dynamic>> sendMessage({
    required int subjectId,
    required String message,
  }) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.post(
      Uri.parse('$baseUrl/api/subjects/$subjectId/messages/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({'message': message}),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to send message');
    }
  }

  // ================================
  // PROJECT COLLABORATION APIs
  // ================================

  Future<List<Map<String, dynamic>>> getProjects({
    String? technology,
    String? duration,
    String? experienceLevel,
    int skip = 0,
    int limit = 20,
  }) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    String url = '$baseUrl/api/projects/?skip=$skip&limit=$limit';
    if (technology != null && technology != 'All') {
      url += '&technology=$technology';
    }
    if (duration != null) {
      url += '&duration=$duration';
    }
    if (experienceLevel != null) {
      url += '&experience_level=$experienceLevel';
    }
    final response = await http.get(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get projects');
    }
  }

  Future<Map<String, dynamic>?> getMyProject() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/projects/my-post'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data;
    } else {
      return null;
    }
  }

  Future<Map<String, dynamic>> createProject({
    required String title,
    required String description,
    required List<String> technologies,
    required List<String> lookingFor,
    required String duration,
    String experienceLevel = 'Beginner',
  }) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.post(
      Uri.parse('$baseUrl/api/projects/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'title': title,
        'description': description,
        'technologies': technologies,
        'looking_for': lookingFor,
        'duration': duration,
        'experience_level': experienceLevel,
      }),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to create project');
    }
  }

  Future<void> deleteProject(int projectId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.delete(
      Uri.parse('$baseUrl/api/projects/$projectId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return;
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to delete project');
    }
  }

  Future<Map<String, dynamic>> showInterest({
    required int projectId,
    String? message,
  }) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.post(
      Uri.parse('$baseUrl/api/projects/$projectId/interest'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({'message': message}),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to show interest');
    }
  }

  Future<List<Map<String, dynamic>>> getMyProjectInterests() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/projects/my-post/interests'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get interests');
    }
  }

  // EVENTS APIs
  Future<List<Map<String, dynamic>>> getEvents({
    String? eventType,
    bool featuredOnly = false,
    bool upcomingOnly = true,
    int skip = 0,
    int limit = 50,
  }) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    String url = '$baseUrl/api/events/?skip=$skip&limit=$limit';
    if (eventType != null && eventType != 'All') {
      url += '&event_type=$eventType';
    }
    if (featuredOnly) url += '&featured_only=true';
    if (upcomingOnly) url += '&upcoming_only=true';
    final response = await http.get(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to get events');
    }
  }

  Future<Map<String, dynamic>> getEventDetails(int eventId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/events/$eventId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get event details');
    }
  }

  Future<Map<String, dynamic>> rsvpToEvent({
    required int eventId,
    required String status,
    String? notes,
  }) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.post(
      Uri.parse('$baseUrl/api/events/$eventId/rsvp/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({'status': status, 'notes': notes}),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to RSVP');
    }
  }

  // RESUME ANALYSIS API
  Future<Map<String, dynamic>> analyzeResume({
    required String jobRole,
    required String resumeContent,
  }) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.post(
      Uri.parse('$baseUrl/api/ai/resume/analyze'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({'job_role': jobRole, 'resume_content': resumeContent}),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to analyze resume');
    }
  }

  Future<List<Map<String, dynamic>>> getResumeAnalysisHistory() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    // Placeholder: no endpoint; always return empty for now.
    return [];
  }

  Future<Map<String, dynamic>> testResumeAnalysis() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/resume/test'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Test failed');
    }
  }

  // MOCK APIs (optional)
  Future<List<Map<String, dynamic>>> getStudentEvents() async {
    await Future.delayed(Duration(milliseconds: 500));
    return [
      {
        'title': 'Tech Fest 2025',
        'date': '2025-09-15',
        'time': '10:00 AM',
        'location': 'Main Auditorium',
        'type': 'Festival'
      },
      {
        'title': 'Career Fair',
        'date': '2025-09-20',
        'time': '09:00 AM',
        'location': 'Sports Complex',
        'type': 'Career'
      },
      {
        'title': 'Mid-term Exams',
        'date': '2025-09-25',
        'time': '09:00 AM',
        'location': 'Exam Hall',
        'type': 'Academic'
      },
    ];
  }

  Future<Map<String, dynamic>> getStudentFeeDetails() async {
    await Future.delayed(Duration(milliseconds: 500));
    return {
      'totalFee': 50000.0,
      'paidAmount': 30000.0,
      'pendingAmount': 20000.0,
      'dueDate': '2025-09-30',
      'status': 'Partial',
      'lastPayment': {
        'amount': 15000.0,
        'date': '2025-07-15',
        'method': 'Online'
      }
    };
  }

  // ================================
  // 🤖 AI COURSE GENERATOR APIs
  // ================================

  Future<List<Map<String, dynamic>>> getMyCourses() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/ai/my-courses'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final courses = List<Map<String, dynamic>>.from(data['courses'] ?? []);
      return courses;
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to get courses');
    }
  }

  Future<Map<String, dynamic>> generateCurriculum(String query) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.post(
      Uri.parse('$baseUrl/api/ai/generate-curriculum-phase1'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({'query': query}),
    );
    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      return result['curriculum'] as Map<String, dynamic>;
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to generate curriculum');
    }
  }

  Future<int?> saveAcceptedCourse(Map<String, dynamic> curriculum) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.post(
      Uri.parse('$baseUrl/api/ai/save-accepted-course'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({'curriculum': curriculum}),
    );
    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      final courseId = result['course_id'] as int?;
      return courseId;
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to save course');
    }
  }

  Future<Map<String, dynamic>> regenerateCurriculumPhase2(
    Map<String, dynamic> currentCurriculum,
    String feedback,
  ) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.post(
      Uri.parse('$baseUrl/api/ai/regenerate-curriculum-phase2'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'current_curriculum': currentCurriculum,
        'feedback': feedback,
      }),
    );
    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      return result['curriculum'] as Map<String, dynamic>;
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to regenerate curriculum');
    }
  }

  Future<Map<String, dynamic>> getCourseDetails(int courseId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/ai/course/$courseId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to get course details');
    }
  }

  Future<void> deleteCourse(int courseId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.delete(
      Uri.parse('$baseUrl/api/ai/course/$courseId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to delete course');
    }
  }

  Future<bool> generateCourseContent(int courseId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.post(
      Uri.parse('$baseUrl/api/ai/generate-course-content/$courseId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to generate content');
    }
  }

  Future<Map<String, dynamic>> getCourseNotes(int courseId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');
    final response = await http.get(
      Uri.parse('$baseUrl/api/ai/course/$courseId/notes'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      return result;
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['detail'] ?? 'Failed to fetch notes');
    }
  }
}
