import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../../auth/auth_providers.dart';
import '../providers/student_providers.dart';
import '../controllers/student_controller.dart';  // ✅ KEEP - Used for controller methods
import 'student_profile_screen.dart';  // ✅ KEEP - Used in StudentHeaderCard
import 'student_fees_screen.dart';  // ✅ KEEP - Used in FeeStatusCard
import '../widgets/student_header_card.dart';
import '../widgets/academic_stats_section.dart';
import '../widgets/fee_status_card.dart';
// import '../widgets/quick_action_grid.dart';
import '../widgets/animated_particles_background.dart';

class StudentDashboardScreen extends ConsumerStatefulWidget {
  const StudentDashboardScreen({Key? key}) : super(key: key);
  @override
  ConsumerState createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends ConsumerState<StudentDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ✅ USES student_controller.dart
      ref.read(studentControllerProvider.notifier).loadFeeDetails();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final isLoading = ref.watch(studentLoadingProvider);
    final errorMessage = ref.watch(studentErrorProvider);

    if (isLoading || currentUser == null) {
      return _buildLoadingState();
    }

    if (errorMessage != null) {
      return _buildErrorState(errorMessage);
    }

    return Scaffold(
      body: Stack(
        children: [
          const AnimatedParticlesBackground(),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: RefreshIndicator(
                onRefresh: () async {
                  // ✅ USES student_controller.dart
                  await ref.read(studentControllerProvider.notifier).loadStudentData();
                },
                color: AppColors.aqua,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      StudentHeaderCard(user: currentUser), // ✅ This widget navigates to student_profile_screen.dart
                      const SizedBox(height: 20),
                      AcademicStatsSection(user: currentUser),
                      const SizedBox(height: 20),
                      const FeeStatusCard(), // ✅ This widget navigates to student_fees_screen.dart
                      const SizedBox(height: 20),
                      // const QuickActionGrid(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.aqua.withOpacity(0.1), AppColors.blue.withOpacity(0.1)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: AppColors.aqua.withOpacity(0.3), blurRadius: 20, spreadRadius: 5),
                  ],
                ),
                child: const CircularProgressIndicator(color: AppColors.aqua, strokeWidth: 3),
              ),
              const SizedBox(height: 24),
              const Text('Loading your dashboard...', style: TextStyle(fontSize: 16, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Iconsax.warning_2, color: AppColors.error, size: 48),
              ),
              const SizedBox(height: 24),
              const Text('Something went wrong', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain)),
              const SizedBox(height: 12),
              Text(error, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary), textAlign: TextAlign.center),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => ref.read(studentControllerProvider.notifier).loadStudentData(), // ✅ USES student_controller.dart
                icon: const Icon(Iconsax.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.aqua,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
