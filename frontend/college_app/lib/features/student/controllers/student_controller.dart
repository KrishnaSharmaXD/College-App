import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user_model.dart';
import '../repositories/student_repository.dart';

enum StudentActionStatus { idle, loading, success, error }

class StudentState {
  final StudentActionStatus status;
  final String? errorMessage;
  final User? currentStudent;
  final List<Map<String, dynamic>>? classrooms;
  final List<Map<String, dynamic>>? subjects;
  final List<Map<String, dynamic>>? circulars;
  final Map<String, dynamic>? selectedClassroom;
  final int? selectedSubjectId;
  final List<Map<String, dynamic>>? subjectNotes;
  final List<Map<String, dynamic>>? subjectAssignments;
  final List<Map<String, dynamic>>? allSubjectContents;
  final List<Map<String, dynamic>>? events;
  final Map<String, dynamic>? feeDetails;
  // Project fields
  final List<Map<String, dynamic>>? projects;
  final Map<String, dynamic>? myProject;
  final List<Map<String, dynamic>>? projectInterests;

  // AI RESUME FIELDS - NEW!
  final Map<String, dynamic>? resumeAnalysis;
  final List<Map<String, dynamic>>? resumeHistory;
  final bool isAnalyzing;

  // AI COURSE GENERATOR FIELDS 
  final List<Map<String, dynamic>>? myCourses;
  final Map<String, dynamic>? generatedCurriculum;
  final bool isCourseGenerating;

  StudentState({
    this.status = StudentActionStatus.idle,
    this.errorMessage,
    this.currentStudent,
    this.classrooms,
    this.subjects,
    this.circulars,
    this.selectedClassroom,
    this.selectedSubjectId,
    this.subjectNotes,
    this.subjectAssignments,
    this.allSubjectContents,
    this.events,
    this.feeDetails,
    this.projects,
    this.myProject,
    this.projectInterests,
    this.resumeAnalysis,
    this.resumeHistory,
    this.isAnalyzing = false,
    this.myCourses,
    this.generatedCurriculum,
    this.isCourseGenerating = false,
  });

  StudentState copyWith({
    StudentActionStatus? status,
    String? errorMessage,
    User? currentStudent,
    List<Map<String, dynamic>>? classrooms,
    List<Map<String, dynamic>>? subjects,
    List<Map<String, dynamic>>? circulars,
    Map<String, dynamic>? selectedClassroom,
    int? selectedSubjectId,
    List<Map<String, dynamic>>? subjectNotes,
    List<Map<String, dynamic>>? subjectAssignments,
    List<Map<String, dynamic>>? allSubjectContents,
    List<Map<String, dynamic>>? events,
    Map<String, dynamic>? feeDetails,
    List<Map<String, dynamic>>? projects,
    Map<String, dynamic>? myProject,
    List<Map<String, dynamic>>? projectInterests,
    Map<String, dynamic>? resumeAnalysis,
    List<Map<String, dynamic>>? resumeHistory,
    bool? isAnalyzing,
    List<Map<String, dynamic>>? myCourses,
    Map<String, dynamic>? generatedCurriculum,
    bool? isCourseGenerating,
  }) {
    return StudentState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      currentStudent: currentStudent ?? this.currentStudent,
      classrooms: classrooms ?? this.classrooms,
      subjects: subjects ?? this.subjects,
      circulars: circulars ?? this.circulars,
      selectedClassroom: selectedClassroom ?? this.selectedClassroom,
      selectedSubjectId: selectedSubjectId ?? this.selectedSubjectId,
      subjectNotes: subjectNotes ?? this.subjectNotes,
      subjectAssignments: subjectAssignments ?? this.subjectAssignments,
      allSubjectContents: allSubjectContents ?? this.allSubjectContents,
      events: events ?? this.events,
      feeDetails: feeDetails ?? this.feeDetails,
      projects: projects ?? this.projects,
      myProject: myProject,
      projectInterests: projectInterests ?? this.projectInterests,
      resumeAnalysis: resumeAnalysis ?? this.resumeAnalysis,
      resumeHistory: resumeHistory ?? this.resumeHistory,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      myCourses: myCourses ?? this.myCourses,
      generatedCurriculum: generatedCurriculum ?? this.generatedCurriculum,
      isCourseGenerating: isCourseGenerating ?? this.isCourseGenerating,
    );
  }
}

class StudentController extends StateNotifier<StudentState> {
  final StudentRepository _studentRepository;

  StudentController(this._studentRepository) : super(StudentState());

  Future<void> loadStudentData() async {
    state = state.copyWith(status: StudentActionStatus.loading);
    try {
      final student = await _studentRepository.getCurrentStudent();
      state = state.copyWith(
        status: StudentActionStatus.success,
        currentStudent: student,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  // CLASSROOM methods
  Future<void> loadClassrooms() async {
    try {
      final classrooms = await _studentRepository.getStudentClassrooms();
      state = state.copyWith(classrooms: classrooms);
    } catch (e) {
      // Handle error silently for now
    }
  }

  Future<void> selectClassroom(int classroomId) async {
    try {
      final classroom = await _studentRepository.getClassroomDetails(classroomId);
      final subjects = await _studentRepository.getClassroomSubjects(classroomId);
      final circulars = await _studentRepository.getClassroomCirculars(classroomId);
      state = state.copyWith(
        selectedClassroom: classroom,
        subjects: subjects,
        circulars: circulars,
        selectedSubjectId: null,
        subjectNotes: null,
        subjectAssignments: null,
        allSubjectContents: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> selectSubject(int subjectId) async {
    state = state.copyWith(selectedSubjectId: subjectId);
    await loadSubjectContent(subjectId);
  }

  Future<void> loadSubjectContent(int subjectId) async {
    try {
      final allContents = await _studentRepository.getSubjectContents(
        subjectId: subjectId,
      );
      final notes = allContents.where((content) =>
        content['content_type'] == 'note' || content['content_type'] == 'announcement'
      ).toList();
      final assignments = allContents.where((content) =>
        content['content_type'] == 'assignment'
      ).toList();
      notes.sort((a, b) => DateTime.parse(b['created_at']).compareTo(DateTime.parse(a['created_at'])));
      assignments.sort((a, b) => DateTime.parse(b['created_at']).compareTo(DateTime.parse(a['created_at'])));
      state = state.copyWith(
        allSubjectContents: allContents,
        subjectNotes: notes,
        subjectAssignments: assignments,
      );
    } catch (e) {
      // Handle error silently
    }
  }

  void clearSelectedClassroom() {
    state = state.copyWith(
      selectedClassroom: null,
      subjects: null,
      circulars: null,
    );
  }

  void clearSelectedSubject() {
    state = state.copyWith(
      selectedSubjectId: null,
      subjectNotes: null,
      subjectAssignments: null,
      allSubjectContents: null,
    );
  }

  // PROJECT COLLABORATION METHODS
  Future<void> loadProjects({String? technology, String? duration, String? experienceLevel}) async {
    try {
      final projects = await _studentRepository.getProjects(
        technology: technology,
        duration: duration,
        experienceLevel: experienceLevel,
      );
      state = state.copyWith(
        projects: projects,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        projects: [],
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> loadMyProject() async {
    try {
      final myProject = await _studentRepository.getMyProject();
      state = state.copyWith(myProject: myProject);
    } catch (e) {
      state = state.copyWith(myProject: null);
    }
  }

  Future<void> refreshAllProjectData() async {
    state = state.copyWith(status: StudentActionStatus.loading);
    try {
      await Future.wait([
        loadMyProject(),
        loadProjects(),
      ]);
      state = state.copyWith(
        status: StudentActionStatus.success,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<bool> createProject({
    required String title,
    required String description,
    required List<String> technologies,
    required List<String> lookingFor,
    required String duration,
    String experienceLevel = 'Beginner',
  }) async {
    state = state.copyWith(status: StudentActionStatus.loading);
    try {
      final project = await _studentRepository.createProject(
        title: title,
        description: description,
        technologies: technologies,
        lookingFor: lookingFor,
        duration: duration,
        experienceLevel: experienceLevel,
      );
      state = state.copyWith(
        status: StudentActionStatus.success,
        myProject: project,
        errorMessage: null,
      );
      await Future.delayed(Duration(milliseconds: 500));
      await refreshAllProjectData();
      return true;
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> deleteProject(Map<String, dynamic> projectToDelete) async {
    if (projectToDelete['id'] == null) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: 'Invalid project ID',
      );
      return false;
    }
    final currentUserId = state.currentStudent?.id;
    if (currentUserId == null || projectToDelete['created_by'] != currentUserId) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: 'You can only delete your own projects',
      );
      return false;
    }
    state = state.copyWith(status: StudentActionStatus.loading);
    try {
      await _studentRepository.deleteProject(projectToDelete['id']);
      if (state.myProject != null && state.myProject!['id'] == projectToDelete['id']) {
        state = state.copyWith(myProject: null);
      }
      state = state.copyWith(
        status: StudentActionStatus.success,
        errorMessage: null,
      );
      await Future.delayed(Duration(milliseconds: 300));
      await refreshAllProjectData();
      return true;
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> showInterest({
    required int projectId,
    String? message,
  }) async {
    state = state.copyWith(status: StudentActionStatus.loading);
    try {
      await _studentRepository.showInterest(
        projectId: projectId,
        message: message,
      );
      state = state.copyWith(
        status: StudentActionStatus.success,
        errorMessage: null,
      );
      await loadProjects();
      return true;
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<void> loadMyProjectInterests() async {
    try {
      final interests = await _studentRepository.getMyProjectInterests();
      state = state.copyWith(projectInterests: interests);
    } catch (e) {
      // Handle silently
    }
  }

  // 🤖 AI RESUME METHODS
  Future<bool> analyzeResume({
    required String jobRole,
    required String resumeContent,
  }) async {
    state = state.copyWith(
      isAnalyzing: true, 
      status: StudentActionStatus.loading,
      errorMessage: null,
    );
    try {
      final analysisResult = await _studentRepository.analyzeResume(
        jobRole: jobRole,
        resumeContent: resumeContent,
      );
      state = state.copyWith(
        status: StudentActionStatus.success,
        resumeAnalysis: analysisResult,
        isAnalyzing: false,
        errorMessage: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
        isAnalyzing: false,
      );
      return false;
    }
  }

  Future<void> loadResumeHistory() async {
    try {
      final history = await _studentRepository.getResumeAnalysisHistory();
      state = state.copyWith(resumeHistory: history);
    } catch (e) {
      state = state.copyWith(resumeHistory: []);
    }
  }

  void clearResumeAnalysis() {
    state = state.copyWith(
      resumeAnalysis: null,
      isAnalyzing: false,
    );
  }

  Future<void> testResumeAnalysis() async {
    try {
      await _studentRepository.testResumeAnalysis();
    } catch (e) {
      rethrow;
    }
  }

  // EVENTS METHODS
  Future<void> loadEvents({
    String? eventType,
    bool featuredOnly = false,
  }) async {
    try {
      final events = await _studentRepository.getEvents(
        eventType: eventType,
        featuredOnly: featuredOnly,
      );
      state = state.copyWith(events: events);
    } catch (e) {
      state = state.copyWith(events: []);
    }
  }

  Future<bool> rsvpToEvent({
    required int eventId,
    required String status,
    String? notes,
  }) async {
    state = state.copyWith(status: StudentActionStatus.loading);
    try {
      await _studentRepository.rsvpToEvent(
        eventId: eventId,
        status: status,
        notes: notes,
      );
      state = state.copyWith(
        status: StudentActionStatus.success,
        errorMessage: null,
      );
      await loadEvents();
      return true;
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  // OTHER METHODS
  Future<void> loadFeeDetails() async {
    try {
      final feeDetails = await _studentRepository.getStudentFeeDetails();
      state = state.copyWith(feeDetails: feeDetails);
    } catch (e) {
      // Handle error silently
    }
  }

  void resetState() {
    state = StudentState();
  }

  // 🤖 AI COURSE GENERATOR METHODS

  Future<void> loadMyCourses() async {
    try {
      final courses = await _studentRepository.getMyCourses();
      state = state.copyWith(
        myCourses: courses,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        myCourses: [],
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<bool> generateCoursePhase1(String query) async {
    state = state.copyWith(
      isCourseGenerating: true,
      status: StudentActionStatus.loading,
      errorMessage: null,
    );
    try {
      final curriculum = await _studentRepository.generateCurriculum(query);
      state = state.copyWith(
        status: StudentActionStatus.success,
        generatedCurriculum: curriculum,
        isCourseGenerating: false,
        errorMessage: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
        isCourseGenerating: false,
      );
      return false;
    }
  }

  Future<int?> saveAcceptedCourse(Map<String, dynamic> curriculum) async {
    state = state.copyWith(
      status: StudentActionStatus.loading,
      errorMessage: null,
    );
    try {
      final courseId = await _studentRepository.saveAcceptedCourse(curriculum);
      state = state.copyWith(
        status: StudentActionStatus.success,
        errorMessage: null,
      );
      return courseId;
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return null;
    }
  }

  Future<Map<String, dynamic>?> regenerateCurriculumPhase2(
    Map<String, dynamic> currentCurriculum,
    String feedback,
  ) async {
    state = state.copyWith(
      isCourseGenerating: true,
      status: StudentActionStatus.loading,
      errorMessage: null,
    );
    try {
      final newCurriculum = await _studentRepository.regenerateCurriculumPhase2(
        currentCurriculum,
        feedback,
      );
      state = state.copyWith(
        status: StudentActionStatus.success,
        generatedCurriculum: newCurriculum,
        isCourseGenerating: false,
        errorMessage: null,
      );
      return newCurriculum;
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
        isCourseGenerating: false,
      );
      return null;
    }
  }

  Future<bool> deleteCourse(int courseId) async {
    state = state.copyWith(status: StudentActionStatus.loading);
    try {
      await _studentRepository.deleteCourse(courseId);
      final updatedCourses = state.myCourses?.where((course) =>
          course['id'] != courseId).toList() ?? [];
      state = state.copyWith(
        status: StudentActionStatus.success,
        myCourses: updatedCourses,
        errorMessage: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<Map<String, dynamic>?> getCourseDetails(int courseId) async {
    try {
      return await _studentRepository.getCourseDetails(courseId);
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return null;
    }
  }

  void clearGeneratedCurriculum() {
    state = state.copyWith(
      generatedCurriculum: null,
      isCourseGenerating: false,
    );
  }

  Future<bool> generateCourseContent(int courseId) async {
    state = state.copyWith(
      isCourseGenerating: true,
      status: StudentActionStatus.loading,
      errorMessage: null,
    );
    try {
      final success = await _studentRepository.generateCourseContent(courseId);
      state = state.copyWith(
        status: StudentActionStatus.success,
        isCourseGenerating: false,
        errorMessage: null,
      );
      return success;
    } catch (e) {
      state = state.copyWith(
        status: StudentActionStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
        isCourseGenerating: false,
      );
      return false;
    }
  }

  Future<Map<String, dynamic>?> getCourseNotes(int courseId) async {
    try {
      final notes = await _studentRepository.getCourseNotes(courseId);
      return notes;
    } catch (e) {
      return null;
    }
  }
}
