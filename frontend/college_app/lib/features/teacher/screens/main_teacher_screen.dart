import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../providers/teacher_providers.dart';
import 'teacher_dashboard_screen.dart';
import 'teacher_events_management_screen.dart';
import '../../student/screens/student_profile_screen.dart';
import '../../../shared/screens/unified_classroom_screen.dart';

class MainTeacherScreen extends ConsumerStatefulWidget {
  const MainTeacherScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MainTeacherScreen> createState() => _MainTeacherScreenState();
}

class _MainTeacherScreenState extends ConsumerState<MainTeacherScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;

  final List<Widget> _screens = const [
    TeacherDashboardScreen(), // Home
    UnifiedClassroomScreen(), // Classroom Management
    TeacherEventsManagementScreen(), // Events Management
    StudentProfileScreen(), // Profile (shared)
  ];

  final List<NavItemData> _navItems = const [
    NavItemData(
      icon: Iconsax.home_2,
      activeIcon: Iconsax.home5,
      label: 'Home',
      gradient: [Color(0xFF667eea), Color(0xFF764ba2)],
    ),
    NavItemData(
      icon: Iconsax.teacher,
      activeIcon: Iconsax.teacher5,
      label: 'Classroom',
      gradient: [Color(0xFF43e97b), Color(0xFF38f9d7)],
    ),
    NavItemData(
      icon: Iconsax.calendar_1,
      activeIcon: Iconsax.calendar5,
      label: 'Events',
      gradient: [Color(0xFFfa709a), Color(0xFFfee140)],
    ),
    NavItemData(
      icon: Iconsax.user,
      activeIcon: Iconsax.user5,
      label: 'Profile',
      gradient: [Color(0xFF30cfd0), Color(0xFF330867)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    // Load teacher data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(teacherControllerProvider.notifier).loadTeacherData();
      ref.read(teacherControllerProvider.notifier).loadClassrooms();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Main Content
          IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          
          // Modern Bottom Navigation
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNav(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 30.r,
            offset: Offset(0, 10.h),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: _navItems[_currentIndex].gradient[0].withValues(alpha: 0.2),
            blurRadius: 20.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.95),
                  Colors.white.withValues(alpha: 0.9),
                ],
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(
                    _navItems.length,
                    (index) => _buildNavItem(index),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final item = _navItems[index];
    final isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
        _animationController.forward(from: 0);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 20.w : 12.w,
          vertical: 12.h,
        ),
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: item.gradient,
                )
              : null,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: item.gradient[0].withValues(alpha: 0.4),
                    blurRadius: 15.r,
                    offset: Offset(0, 5.h),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: child,
                );
              },
              child: Icon(
                isActive ? item.activeIcon : item.icon,
                key: ValueKey(isActive),
                color: isActive ? Colors.white : AppColors.textSecondary,
                size: isActive ? 24.sp : 22.sp,
              ),
            ),
            
            // Label (only show when active)
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: isActive
                  ? Row(
                      children: [
                        SizedBox(width: 8.w),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    )
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }
}

class NavItemData {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final List<Color> gradient;

  const NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.gradient,
  });
}
