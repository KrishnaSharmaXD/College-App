import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/teacher_repository.dart';
import '../controllers/teacher_controller.dart';

// Repository Provider
final teacherRepositoryProvider = Provider<TeacherRepository>((ref) {
  return TeacherRepository();
});

// Main Controller Provider
final teacherControllerProvider = StateNotifierProvider<TeacherController, TeacherState>((ref) {
  final teacherRepository = ref.read(teacherRepositoryProvider);
  return TeacherController(teacherRepository);
});

// Loading State Provider
final teacherLoadingProvider = Provider<bool>((ref) {
  return ref.watch(teacherControllerProvider).isLoading;
});

// Error State Provider
final teacherErrorProvider = Provider<String?>((ref) {
  return ref.watch(teacherControllerProvider).errorMessage;
});

// Classrooms Provider
final teacherClassroomsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  return ref.watch(teacherControllerProvider).classrooms;
});

// Subjects Provider
final teacherSubjectsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  return ref.watch(teacherControllerProvider).subjects;
});

// Contents Provider
final teacherContentsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  return ref.watch(teacherControllerProvider).contents;
});

// Events Provider
final teacherEventsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  return ref.watch(teacherControllerProvider).events;
});

// Circulars Provider
final teacherCircularsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  return ref.watch(teacherControllerProvider).circulars;
});

// Dashboard Stats Provider
final teacherDashboardStatsProvider = Provider<Map<String, dynamic>?>((ref) {
  return ref.watch(teacherControllerProvider).dashboardStats;
});

// Individual Dashboard Stat Providers for easy access
final teacherTotalClassroomsProvider = Provider<int>((ref) {
  final stats = ref.watch(teacherDashboardStatsProvider);
  return stats?['total_classrooms'] ?? 0;
});

final teacherTotalStudentsProvider = Provider<int>((ref) {
  final stats = ref.watch(teacherDashboardStatsProvider);
  return stats?['total_students'] ?? 0;
});

final teacherTotalSubjectsProvider = Provider<int>((ref) {
  final stats = ref.watch(teacherDashboardStatsProvider);
  return stats?['total_subjects'] ?? 0;
});

// Dashboard Stats Loading Provider
final teacherDashboardLoadingProvider = Provider<bool>((ref) {
  final stats = ref.watch(teacherDashboardStatsProvider);
  final isLoading = ref.watch(teacherLoadingProvider);
  
  // Return true if loading and no stats available yet
  return isLoading && stats == null;
});

// Computed provider for classroom count (keeps compatibility with existing code)
final teacherClassroomCountProvider = Provider<int>((ref) {
  final classrooms = ref.watch(teacherClassroomsProvider);
  return classrooms?.length ?? 0;
});

// Computed provider for events count
final teacherEventsCountProvider = Provider<int>((ref) {
  final events = ref.watch(teacherEventsProvider);
  return events?.length ?? 0;
});

// Provider to check if teacher has any data loaded
final teacherHasDataProvider = Provider<bool>((ref) {
  final classrooms = ref.watch(teacherClassroomsProvider);
  final stats = ref.watch(teacherDashboardStatsProvider);
  return classrooms != null || stats != null;
});

// Provider for quick stats summary (useful for dashboard cards)
final teacherStatsSummaryProvider = Provider<Map<String, int>>((ref) {
  final stats = ref.watch(teacherDashboardStatsProvider);
  return {
    'classrooms': stats?['total_classrooms'] ?? 0,
    'students': stats?['total_students'] ?? 0,
    'subjects': stats?['total_subjects'] ?? 0,
  };
});

// Event Analytics Providers 
final eventAnalyticsProvider = Provider<Map<String, dynamic>?>((ref) {
  return ref.watch(teacherControllerProvider).currentEventAnalytics;
});

final eventRSVPsProvider = Provider<List<Map<String, dynamic>>?>((ref) {
  return ref.watch(teacherControllerProvider).currentEventRSVPs;
});
