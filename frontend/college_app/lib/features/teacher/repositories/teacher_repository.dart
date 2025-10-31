import '../../../core/api.dart';
import '../../../models/user_model.dart';
import '../../../core/storage.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class TeacherRepository {
  final StorageService _storageService = StorageService();
  static const String baseUrl = 'http://127.0.0.1:8000';

  Future<User> getCurrentTeacher() async {
    try {
      final token = await _storageService.getToken();
      if (token == null) {
        throw Exception('No auth token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/api/users/me'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final userData = json.decode(response.body);
        return User.fromJson(userData);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to get user profile');
      }
    } catch (e) {
      rethrow;
    }
  }

  // CLASSROOM APIs
  Future<List<Map<String, dynamic>>> getTeacherClassrooms() async {
    try {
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
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchAvailableCourses() async {
  final token = await _storageService.getToken();
  if (token == null) throw Exception('No auth token found');
  final response = await http.get(
    Uri.parse('$baseUrl/api/classrooms/courses/'),
    headers: {'Authorization': 'Bearer $token'},
  );
  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body);
    return data.cast<Map<String, dynamic>>();
  } else {
    throw Exception('Failed to fetch courses');
  }
}


Future<Map<String, dynamic>> createClassroom({
  required String name,
  String? description,
  required int course_id,
  required int semester,
  required int year,
}) async {
  final token = await _storageService.getToken();
  if (token == null) throw Exception('No auth token found');
  final body = {
    'name': name,
    'description': description,
    'course_id': course_id,
    'semester': semester,
    'year': year,
  };
  final response = await http.post(
    Uri.parse('$baseUrl/api/classrooms/'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: json.encode(body),
  );
  if (response.statusCode == 200 || response.statusCode == 201) {
    return json.decode(response.body);
  } else {
    final errorData = json.decode(response.body);
    throw Exception(errorData['detail'] ?? 'Failed to create classroom');
  }
}


  Future<Map<String, dynamic>> joinClassroom(String inviteCode) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.post(
        Uri.parse('$baseUrl/api/classrooms/join/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'invite_code': inviteCode,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to join classroom');
      }
    } catch (e) {
      rethrow;
    }
  }

Future<Map<String, dynamic>> generateInviteCode({
  required int classroomId,
}) async {
  try {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('No auth token found');

    final response = await http.post(
      Uri.parse('$baseUrl/api/classrooms/$classroomId/invite-codes/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'role': 'teacher', // Always hardcoded now!
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(
          errorData['detail'] ?? 'Failed to generate invite code');
    }
  } catch (e) {
    rethrow;
  }
}

  Future<List<Map<String, dynamic>>> getClassroomSubjects(
      int classroomId) async {
    try {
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
    } catch (e) {
      rethrow;
    }
  }

// CONTENT CREATION API
  Future<Map<String, dynamic>> createContent({
    required int subjectId,
    required String title,
    String? description,
    required String contentType, // 'note', 'assignment', 'announcement'
    String? dueDate,
  }) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      Map<String, dynamic> requestBody = {
        'title': title,
        'description': description,
        'content_type': contentType,
      };

      // Add due_date only if provided and for assignments
      if (dueDate != null && contentType == 'assignment') {
        requestBody['due_date'] = dueDate;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/subjects/$subjectId/contents/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to create content');
      }
    } catch (e) {
      rethrow;
    }
  }

// GET SUBJECT CONTENTS (for teachers)
  Future<List<Map<String, dynamic>>> getSubjectContents({
    required int subjectId,
    String? contentType,
  }) async {
    try {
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
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createCircular({
    required int classroomId,
    required String title,
    String? description,
  }) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.post(
        Uri.parse('$baseUrl/api/classrooms/$classroomId/circulars/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'title': title,
          'description': description,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to create circular');
      }
    } catch (e) {
      rethrow;
    }
  }

// Add these methods to your TeacherRepository class:

// Delete circular
  Future<void> deleteCircular({
    required int classroomId,
    required int circularId,
  }) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.delete(
        Uri.parse(
            '$baseUrl/api/classrooms/$classroomId/circulars/$circularId/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to delete circular');
      }
    } catch (e) {
      rethrow;
    }
  }

// Delete subject
  Future<void> deleteSubject({
    required int classroomId,
    required int subjectId,
  }) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.delete(
        Uri.parse('$baseUrl/api/classrooms/$classroomId/subjects/$subjectId/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to delete subject');
      }
    } catch (e) {
      rethrow;
    }
  }

// Delete content
  Future<void> deleteContent({
    required int subjectId,
    required int contentId,
  }) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.delete(
        Uri.parse('$baseUrl/api/subjects/$subjectId/contents/$contentId/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to delete content');
      }
    } catch (e) {
      rethrow;
    }
  }

// Add this method to your TeacherRepository:
  Future<void> deleteClassroom(int classroomId) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.delete(
        Uri.parse('$baseUrl/api/classrooms/$classroomId/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to delete classroom');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getClassroomCirculars(
      int classroomId) async {
    try {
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
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createSubject({
    required int classroomId,
    required String name,
    String? description,
    required int teacherId,
  }) async {
    try {
      print('📡 REPO: createSubject called');
      print('  URL: $baseUrl/api/classrooms/$classroomId/subjects/');

      final token = await _storageService.getToken();
      if (token == null) {
        print('📡 REPO: No token!');
        throw Exception('No auth token found');
      }

      print('📡 REPO: Token found, making request...');
      print('📡 REPO: Body: ${json.encode({
            'name': name,
            'description': description,
            'teacher_id': teacherId,
          })}');

      final response = await http.post(
        Uri.parse('$baseUrl/api/classrooms/$classroomId/subjects/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'name': name,
          'description': description,
          'teacher_id': teacherId,
        }),
      );

      print('📡 REPO: Response status: ${response.statusCode}');
      print('📡 REPO: Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to create subject');
      }
    } catch (e) {
      print('📡 REPO: Exception: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getTeacherDashboard() async {
    try {
      print('🔍 REPO: Starting getTeacherDashboard...');

      final token = await _storageService.getToken();
      if (token == null) {
        print('🔍 REPO: No token found!');
        throw Exception('Not authenticated');
      }

      final url = '$baseUrl/api/teacher/dashboard';
      print('🔍 REPO: Calling $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('🔍 REPO: Response status: ${response.statusCode}');
      print('🔍 REPO: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('🔍 REPO: Exception: $e');
      rethrow;
    }
  }

// ================================
// TEACHER EVENT MANAGEMENT APIs
// ================================

// GET TEACHER'S EVENTS
  Future<List<Map<String, dynamic>>> getTeacherEvents() async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');
      final response = await http.get(
        // FIXED ENDPOINT:
        Uri.parse('$baseUrl/api/events/teacher/events'), // <-- correct!
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to get teacher events');
      }
    } catch (e) {
      rethrow;
    }
  }

// CREATE EVENT
  Future<Map<String, dynamic>> createEvent({
    required String title,
    required String description,
    required String eventType,
    required DateTime startDate,
    DateTime? endDate,
    required String location,
    String? venueDetails,
    String? organizerFaculty,
    int? maxParticipants,
    DateTime? registrationDeadline,
    String? requirements,
    bool isFeatured = false,
  }) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final requestBody = {
        'title': title,
        'description': description,
        'event_type': eventType,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'location': location,
        'venue_details': venueDetails,
        'organizer_faculty': organizerFaculty,
        'max_participants': maxParticipants,
        'registration_deadline': registrationDeadline?.toIso8601String(),
        'requirements': requirements,
        'is_featured': isFeatured,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/api/events/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to create event');
      }
    } catch (e) {
      rethrow;
    }
  }

// UPDATE EVENT
  Future<Map<String, dynamic>> updateEvent({
    required int eventId,
    required String title,
    required String description,
    required String eventType,
    required DateTime startDate,
    DateTime? endDate,
    required String location,
    String? venueDetails,
    String? organizerFaculty,
    int? maxParticipants,
    DateTime? registrationDeadline,
    String? requirements,
    bool isFeatured = false,
  }) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final requestBody = {
        'title': title,
        'description': description,
        'event_type': eventType,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'location': location,
        'venue_details': venueDetails,
        'organizer_faculty': organizerFaculty,
        'max_participants': maxParticipants,
        'registration_deadline': registrationDeadline?.toIso8601String(),
        'requirements': requirements,
        'is_featured': isFeatured,
      };

      final response = await http.put(
        Uri.parse('$baseUrl/api/events/$eventId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to update event');
      }
    } catch (e) {
      rethrow;
    }
  }

// DELETE EVENT
  Future<void> deleteEvent(int eventId) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.delete(
        Uri.parse('$baseUrl/api/events/$eventId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to delete event');
      }
    } catch (e) {
      rethrow;
    }
  }

// GET EVENT ANALYTICS
  Future<Map<String, dynamic>> getEventAnalytics(int eventId) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.get(
        Uri.parse('$baseUrl/api/events/$eventId/analytics'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get event analytics');
      }
    } catch (e) {
      rethrow;
    }
  }

// GET EVENT RSVPS
  Future<List<Map<String, dynamic>>> getEventRSVPs(int eventId) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.get(
        Uri.parse('$baseUrl/api/events/$eventId/rsvps'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to get event RSVPs');
      }
    } catch (e) {
      rethrow;
    }
  }

// TOGGLE EVENT STATUS
  Future<Map<String, dynamic>> toggleEventStatus(int eventId) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.patch(
        Uri.parse('$baseUrl/api/events/$eventId/toggle-status'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to toggle event status');
      }
    } catch (e) {
      rethrow;
    }
  }

// TOGGLE FEATURED STATUS
  Future<Map<String, dynamic>> toggleFeaturedStatus(int eventId) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.patch(
        Uri.parse('$baseUrl/api/events/$eventId/toggle-featured'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to toggle featured status');
      }
    } catch (e) {
      rethrow;
    }
  }

// EXPORT EVENT DATA
  Future<Map<String, dynamic>> exportEventData(int eventId) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.get(
        Uri.parse('$baseUrl/api/events/$eventId/export'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to export event data');
      }
    } catch (e) {
      rethrow;
    }
  }
}
