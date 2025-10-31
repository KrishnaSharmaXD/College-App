import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user_model.dart';
import '../repositories/student_repository.dart';
import '../controllers/student_controller.dart';

// Repository provider
final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return StudentRepository();
});

// Controller provider
final studentControllerProvider = StateNotifierProvider<StudentController, StudentState>((ref) {
  return StudentController(ref.watch(studentRepositoryProvider));
});

// Current student provider
final currentStudentProvider = Provider<User?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.currentStudent;
});

// CLASSROOM providers
final studentClassroomsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.classrooms;
});

final selectedClassroomProvider = Provider<Map<String, dynamic>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.selectedClassroom;
});

final classroomSubjectsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.subjects;
});

final classroomCircularsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.circulars;
});

// SUBJECT CONTENT providers
final selectedSubjectIdProvider = Provider<int?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.selectedSubjectId;
});

final subjectNotesProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.subjectNotes;
});

final subjectAssignmentsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.subjectAssignments;
});

// PROJECT DATA PROVIDERS
final projectsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.projects;
});

final myProjectProvider = Provider<Map<String, dynamic>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.myProject;
});

final projectInterestsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.projectInterests;
});

// Other student providers

final studentEventsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.events;
});

final studentFeeDetailsProvider = Provider<Map<String, dynamic>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.feeDetails;
});

// Loading state provider
final studentLoadingProvider = Provider<bool>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.status == StudentActionStatus.loading;
});

// Error state provider  
final studentErrorProvider = Provider<String?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.status == StudentActionStatus.error ? studentState.errorMessage : null;
});

// Add these providers

// Resume analysis result provider
final resumeAnalysisProvider = Provider<Map<String, dynamic>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.resumeAnalysis;
});

// Resume analysis loading state provider
final resumeAnalyzingProvider = Provider<bool>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.isAnalyzing;
});

// Resume history provider
final resumeHistoryProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  final studentState = ref.watch(studentControllerProvider);
  return studentState.resumeHistory;
});


// Course Generator Providers
final myCoursesProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  return ref.watch(studentControllerProvider).myCourses;
});

final generatedCurriculumProvider = Provider<Map<String, dynamic>?>((ref) {
  return ref.watch(studentControllerProvider).generatedCurriculum;
});

final courseGeneratingProvider = Provider<bool>((ref) {
  return ref.watch(studentControllerProvider).isCourseGenerating;
});
