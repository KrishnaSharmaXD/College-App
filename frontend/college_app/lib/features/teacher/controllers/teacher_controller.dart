import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/teacher_repository.dart';

class TeacherState {
  final bool isLoading;
  final String? errorMessage;
  final List<Map<String, dynamic>>? classrooms;
  final List<Map<String, dynamic>>? subjects;
  final List<Map<String, dynamic>>? contents;
  final List<Map<String, dynamic>>? events;
  final List<Map<String, dynamic>>? circulars;
  final Map<String, dynamic>? dashboardStats;
  final Map<String, dynamic>? currentEventAnalytics;
  final List<Map<String, dynamic>>? currentEventRSVPs;

  TeacherState({
    this.isLoading = false,
    this.errorMessage,
    this.classrooms,
    this.subjects,
    this.contents,
    this.events,
    this.circulars,
    this.dashboardStats,
    this.currentEventAnalytics,
    this.currentEventRSVPs,
  });

  TeacherState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<Map<String, dynamic>>? classrooms,
    List<Map<String, dynamic>>? subjects,
    List<Map<String, dynamic>>? contents,
    List<Map<String, dynamic>>? events,
    List<Map<String, dynamic>>? circulars,
    Map<String, dynamic>? dashboardStats,
    Map<String, dynamic>? currentEventAnalytics,
    List<Map<String, dynamic>>? currentEventRSVPs,
  }) {
    return TeacherState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      classrooms: classrooms ?? this.classrooms,
      subjects: subjects ?? this.subjects,
      contents: contents ?? this.contents,
      events: events ?? this.events,
      circulars: circulars ?? this.circulars,
      dashboardStats: dashboardStats ?? this.dashboardStats,
      currentEventAnalytics:
          currentEventAnalytics ?? this.currentEventAnalytics,
      currentEventRSVPs: currentEventRSVPs ?? this.currentEventRSVPs,
    );
  }
}

class TeacherController extends StateNotifier<TeacherState> {
  final TeacherRepository _teacherRepository;

  TeacherController(this._teacherRepository) : super(TeacherState());

  // 🆕 Load dashboard statistics
 Future<void> loadDashboardStats() async {
  print('🔍 CONTROLLER: loadDashboardStats() called');
  try {
    print('🔍 CONTROLLER: Setting loading state...');
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    print('🔍 CONTROLLER: Calling repository.getTeacherDashboard()...');
    final stats = await _teacherRepository.getTeacherDashboard();
    
    print('🔍 CONTROLLER: Got stats from repository: $stats');
    
    state = state.copyWith(
      dashboardStats: stats,
      isLoading: false,
    );
    
    print('🔍 CONTROLLER: State updated successfully');
    print('🔍 CONTROLLER: New state dashboardStats: ${state.dashboardStats}');
  } catch (e) {
    print('🔍 CONTROLLER: ERROR: $e');
    state = state.copyWith(
      isLoading: false,
      errorMessage: e.toString(),
    );
    print('🔍 CONTROLLER: Error state set: ${state.errorMessage}');
  }
}

  // Load teacher data (existing method - updated)
  Future<void> loadTeacherData() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      // Load both dashboard stats and classrooms together
      await Future.wait([
        loadDashboardStats(),
        loadClassrooms(),
      ]);

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

Future<List<Map<String, dynamic>>?> fetchAvailableCourses() async {
  try {
    return await _teacherRepository.fetchAvailableCourses();
  } catch (e) {
    state = state.copyWith(errorMessage: e.toString());
    return null;
  }
}


  // Load classrooms (existing method)
  Future<void> loadClassrooms() async {
    try {
      if (state.classrooms == null) {
        state = state.copyWith(isLoading: true, errorMessage: null);
      }

      final classrooms = await _teacherRepository.getTeacherClassrooms();
      state = state.copyWith(
        classrooms: classrooms,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  // Create classroom (existing method)
Future<bool> createClassroom({
  required String name,
  String? description,
  required int course_id,
  required int semester,
  required int year,
}) async {
  try {
    state = state.copyWith(isLoading: true, errorMessage: null);

    await _teacherRepository.createClassroom(
      name: name,
      description: description,
      course_id: course_id,
      semester: semester,
      year: year,
    );

    // Reload classrooms and dashboard stats after creation
    await Future.wait([
      loadClassrooms(),
      loadDashboardStats(),
    ]);

    state = state.copyWith(isLoading: false);
    return true;
  } catch (e) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: e.toString(),
    );
    return false;
  }
}


  // Delete classroom (existing method - updated)
  Future<bool> deleteClassroom(int classroomId) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.deleteClassroom(classroomId);

      // Reload classrooms and dashboard stats after deletion
      await Future.wait([
        loadClassrooms(),
        loadDashboardStats(), // 🆕 Update stats after classroom deletion
      ]);

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Load classroom subjects (existing method)
  Future<void> loadClassroomSubjects(int classroomId) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      final subjects =
          await _teacherRepository.getClassroomSubjects(classroomId);
      state = state.copyWith(
        subjects: subjects,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  // Create subject (existing method - updated)
  Future<bool> createSubject({
    required int classroomId,
    required String name,
    String? description,
    required int teacherId,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.createSubject(
        classroomId: classroomId,
        name: name,
        description: description,
        teacherId: teacherId,
      );

      // Reload subjects and dashboard stats after creation
      await Future.wait([
        loadClassroomSubjects(classroomId),
        loadDashboardStats(), // 🆕 Update stats after subject creation
      ]);

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Delete subject (existing method - updated)
  Future<bool> deleteSubject({
    required int classroomId,
    required int subjectId,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.deleteSubject(
        classroomId: classroomId,
        subjectId: subjectId,
      );

      // Reload subjects and dashboard stats after deletion
      await Future.wait([
        loadClassroomSubjects(classroomId),
        loadDashboardStats(), // 🆕 Update stats after subject deletion
      ]);

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

// Generate invite code
// Generate invite code (ALWAYS for teacher, no role param needed)
Future<String?> generateInviteCode({
  required int classroomId,
}) async {
  try {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final dynamic response = await _teacherRepository.generateInviteCode(
      classroomId: classroomId,
    );

    String? inviteCode;
    if (response is Map<String, dynamic> && response.containsKey('code')) {
      inviteCode = response['code'] as String?;
    } else if (response is String) {
      inviteCode = response;
    }

    state = state.copyWith(isLoading: false);
    return inviteCode;
  } catch (e) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: e.toString(),
    );
    return null;
  }
}

  // Join classroom (existing method)
  Future<bool> joinClassroom(String inviteCode) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.joinClassroom(inviteCode);

      // Reload classrooms and dashboard stats after joining
      await Future.wait([
        loadClassrooms(),
        loadDashboardStats(), // 🆕 Update stats after joining classroom
      ]);

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Load teacher events (existing method)
  Future<void> loadTeacherEvents() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      final events = await _teacherRepository.getTeacherEvents();
      state = state.copyWith(
        events: events,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  // Create event (existing method)
  Future<bool> createEvent({
    required String title,
    required String description,
    required String eventType,
    required DateTime startDate,
    required String location,
    DateTime? endDate,
    String? venueDetails,
    String? organizerFaculty,
    int? maxParticipants,
    DateTime? registrationDeadline,
    String? requirements,
    bool isFeatured = false,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.createEvent(
        title: title,
        description: description,
        eventType: eventType,
        startDate: startDate,
        location: location,
        endDate: endDate,
        venueDetails: venueDetails,
        organizerFaculty: organizerFaculty,
        maxParticipants: maxParticipants,
        registrationDeadline: registrationDeadline,
        requirements: requirements,
        isFeatured: isFeatured,
      );

      await loadTeacherEvents();
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Update event (existing method)
  Future<bool> updateEvent({
    required int eventId,
    required String title,
    required String description,
    required String eventType,
    required DateTime startDate,
    required String location,
    DateTime? endDate,
    String? venueDetails,
    String? organizerFaculty,
    int? maxParticipants,
    DateTime? registrationDeadline,
    String? requirements,
    bool isFeatured = false,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.updateEvent(
        eventId: eventId,
        title: title,
        description: description,
        eventType: eventType,
        startDate: startDate,
        location: location,
        endDate: endDate,
        venueDetails: venueDetails,
        organizerFaculty: organizerFaculty,
        maxParticipants: maxParticipants,
        registrationDeadline: registrationDeadline,
        requirements: requirements,
        isFeatured: isFeatured,
      );

      await loadTeacherEvents();
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Delete event (existing method)
  Future<bool> deleteEvent(int eventId) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.deleteEvent(eventId);
      await loadTeacherEvents();

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Toggle featured status (existing method)
  Future<bool> toggleFeaturedStatus(int eventId) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.toggleFeaturedStatus(eventId);
      await loadTeacherEvents();

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Load event analytics
Future<void> loadEventAnalytics(int eventId) async {
  try {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final analytics = await _teacherRepository.getEventAnalytics(eventId);
    state = state.copyWith(
      currentEventAnalytics: analytics,
      isLoading: false,
    );
  } catch (e) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: e.toString(),
    );
  }
}

  // Load event RSVPs (existing method)
Future<void> loadEventRSVPs(int eventId) async {
  try {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final rsvps = await _teacherRepository.getEventRSVPs(eventId);
    state = state.copyWith(
      currentEventRSVPs: rsvps,
      isLoading: false,
    );
  } catch (e) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: e.toString(),
    );
  }
}

  // Load classroom circulars (existing method)
  Future<void> loadClassroomCirculars(int classroomId) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      final circulars =
          await _teacherRepository.getClassroomCirculars(classroomId);
      state = state.copyWith(
        circulars: circulars,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  // Create circular (existing method)
  Future<bool> createCircular({
    required int classroomId,
    required String title,
    String? description,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.createCircular(
        classroomId: classroomId,
        title: title,
        description: description,
      );

      await loadClassroomCirculars(classroomId);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Delete circular (existing method)
  Future<bool> deleteCircular({
    required int classroomId,
    required int circularId,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.deleteCircular(
        classroomId: classroomId,
        circularId: circularId,
      );

      await loadClassroomCirculars(classroomId);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Create content (existing method)
  Future<bool> createContent({
    required int subjectId,
    required String title,
    String? description,
    required String contentType,
    String? dueDate,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      await _teacherRepository.createContent(
        subjectId: subjectId,
        title: title,
        description: description,
        contentType: contentType,
        dueDate: dueDate,
      );

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}
