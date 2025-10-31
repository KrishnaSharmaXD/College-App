import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/auth_providers.dart';
import '../features/auth/auth_controller.dart';
import 'login_screen.dart';
import '../features/admin/screens/admin_dashboard_screen.dart';
import '../features/student/screens/main_student_screen.dart';
import '../features/teacher/screens/main_teacher_screen.dart'; // Add this import

class AuthWrapper extends ConsumerStatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  ConsumerState<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends ConsumerState<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authControllerProvider.notifier).checkAuthStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = ref.watch(currentUserProvider);

    switch (authState.status) {
      case AuthStatus.initial:
      case AuthStatus.loading:
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );

      case AuthStatus.authenticated:
        // THREE-WAY ROUTING based on role
        if (user?.role == 'admin') {
          return const AdminDashboardScreen();
        } else if (user?.role == 'teacher') {
          return const MainTeacherScreen(); // Teacher screen
        } else {
          return const MainStudentScreen(); // Student screen
        }

      case AuthStatus.unauthenticated:
      case AuthStatus.error:
        return const LoginScreen();
    }
  }
}
