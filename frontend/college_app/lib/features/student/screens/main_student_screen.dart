import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../providers/student_providers.dart';
import '../controllers/student_controller.dart';
import 'student_dashboard_screen.dart';
import 'student_events_screen.dart';
import 'project_collab_screen.dart';
import 'ai_hub_screen.dart';
import '../../../shared/screens/unified_classroom_screen.dart';

class MainStudentScreen extends ConsumerStatefulWidget {
  const MainStudentScreen({Key? key}) : super(key: key);
  @override
  ConsumerState createState() => _MainStudentScreenState();
}

class _MainStudentScreenState extends ConsumerState<MainStudentScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _fabController;

  final List<Widget> _screens = const [
    StudentDashboardScreen(), // Home
    UnifiedClassroomScreen(), // Classroom
    StudentEventsScreen(), // Events
    ProjectCollabScreen(), // Projects
    AIHubScreen(), // AI Hub
  ];

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(studentControllerProvider.notifier).loadStudentData();
    });
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildModernBottomNav(),
    );
  }

  Widget _buildModernBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(0.95),
                  Colors.white.withOpacity(0.98),
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(0, Iconsax.home, Iconsax.home_15, 'Home', AppColors.aqua),
                    _buildNavItem(1, Iconsax.book_1, Iconsax.book, 'Classroom', AppColors.blue),
                    _buildNavItem(2, Iconsax.calendar, Iconsax.calendar_15, 'Events', AppColors.purple),
                    _buildNavItem(3, Iconsax.people, Iconsax.profile_2user5, 'Projects', AppColors.bronze),
                    _buildNavItem(4, Iconsax.cpu, Iconsax.cpu5, 'AI Hub', AppColors.indigo),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData iconOutline, IconData iconFilled, String label, Color color) {
    final isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
        _fabController.reset();
        _fabController.forward();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 14 : 10,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color.withOpacity(0.15), color.withOpacity(0.08)],
                )
              : null,
          borderRadius: BorderRadius.circular(14),
          border: isActive ? Border.all(color: color.withOpacity(0.3), width: 1.5) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: child,
                );
              },
              child: Icon(
                isActive ? iconFilled : iconOutline,
                key: ValueKey(isActive),
                color: isActive ? color : AppColors.textSecondary,
                size: isActive ? 26 : 22,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: isActive ? 11 : 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? color : AppColors.textSecondary,
                letterSpacing: isActive ? 0.3 : 0,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
