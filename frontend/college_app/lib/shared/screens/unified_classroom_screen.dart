import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter/services.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../../features/auth/auth_providers.dart';
import '../../features/student/providers/student_providers.dart';
import '../../features/teacher/providers/teacher_providers.dart';
import '../../features/teacher/screens/create_classroom_screen.dart';
import 'unified_classroom_detail_screen.dart';

class UnifiedClassroomScreen extends ConsumerStatefulWidget {
  const UnifiedClassroomScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<UnifiedClassroomScreen> createState() =>
      _UnifiedClassroomScreenState();
}

class _UnifiedClassroomScreenState extends ConsumerState<UnifiedClassroomScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user?.role == 'teacher') {
        ref.read(teacherControllerProvider.notifier).loadClassrooms();
      } else {
        ref.read(studentControllerProvider.notifier).loadClassrooms();
      }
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
    final isTeacher = (currentUser != null && currentUser.role == 'teacher');
    final classrooms = isTeacher
        ? ref.watch(teacherClassroomsProvider) ?? []
        : ref.watch(studentClassroomsProvider) ?? [];
    final isLoading = isTeacher
        ? ref.watch(teacherLoadingProvider)
        : ref.watch(studentLoadingProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(isTeacher),
          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: const Color(0xFF43e97b),
                          strokeWidth: 3,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Loading classrooms...',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      if (isTeacher) {
                        await ref
                            .read(teacherControllerProvider.notifier)
                            .loadClassrooms();
                      } else {
                        await ref
                            .read(studentControllerProvider.notifier)
                            .loadClassrooms();
                      }
                    },
                    color: const Color(0xFF43e97b),
                    child: Column(
                      children: [
                        if (isTeacher) _buildJoinClassroomSection(),
                        Expanded(
                          child: classrooms.isEmpty
                              ? _buildEmptyState(isTeacher)
                              : FadeTransition(
                                  opacity: _animationController,
                                  child: ListView.builder(
                                    padding: EdgeInsets.all(16.w),
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    itemCount: classrooms.length,
                                    itemBuilder: (context, index) {
                                      return _buildClassroomCard(
                                          classrooms[index], isTeacher);
                                    },
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: isTeacher ? _buildFloatingActionButton() : null,
    );
  }

  Widget _buildHeader(bool isTeacher) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF43e97b), Color(0xFF38f9d7)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF43e97b).withValues(alpha: 0.3),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  Iconsax.teacher5,
                  color: Colors.white,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isTeacher ? 'My Classrooms' : 'Classrooms',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      isTeacher
                          ? 'Manage & collaborate'
                          : 'Your learning spaces',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      if (isTeacher) {
                        ref
                            .read(teacherControllerProvider.notifier)
                            .loadClassrooms();
                      } else {
                        ref
                            .read(studentControllerProvider.notifier)
                            .loadClassrooms();
                      }
                    },
                    borderRadius: BorderRadius.circular(12.r),
                    child: Padding(
                      padding: EdgeInsets.all(10.w),
                      child: Icon(
                        Iconsax.refresh,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJoinClassroomSection() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF667eea).withValues(alpha: 0.12),
            const Color(0xFF764ba2).withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFF667eea).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withValues(alpha: 0.15),
            blurRadius: 15.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  ),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(Iconsax.login, color: Colors.white, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                // ✅ Changed to Expanded to take available space
                child: Text(
                  'Join a Classroom',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textMain,
                  ),
                ),
              ),
              SizedBox(width: 8.w), // ✅ Added small spacing
              Flexible(
                // ✅ Wrapped button with Flexible to prevent overflow
                child: ElevatedButton.icon(
                  onPressed: _showJoinClassroomDialog,
                  icon: Icon(Iconsax.keyboard, size: 16.sp),
                  label: Text('Enter Code', style: TextStyle(fontSize: 13.sp)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF667eea),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical:
                            10.h), // ✅ Reduced horizontal padding slightly
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            "Paste your invite code from a colleague to join their classroom as a co-teacher.",
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  void _showJoinClassroomDialog() {
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Iconsax.login, color: Colors.white, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            Text(
              'Join Classroom',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the classroom invite code:',
              style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: codeController,
              decoration: InputDecoration(
                labelText: 'Invite Code',
                hintText: 'TCH-XYZ789',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide:
                      BorderSide(color: const Color(0xFF667eea), width: 2),
                ),
                prefixIcon: Icon(Iconsax.code, color: const Color(0xFF667eea)),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (codeController.text.trim().isNotEmpty) {
                Navigator.pop(context);
                final success = await ref
                    .read(teacherControllerProvider.notifier)
                    .joinClassroom(codeController.text.trim());

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Iconsax.tick_circle,
                              color: Colors.white, size: 18.sp),
                          SizedBox(width: 12.w),
                          const Text('Successfully joined classroom!'),
                        ],
                      ),
                      backgroundColor: AppColors.success,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  );
                  ref.read(teacherControllerProvider.notifier).loadClassrooms();
                } else if (mounted) {
                  final teacherState = ref.read(teacherControllerProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Failed: ${teacherState.errorMessage ?? "Unknown error"}'),
                      backgroundColor: AppColors.error,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667eea),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return Padding(
      padding: EdgeInsets.only(bottom: 90.h),
      child: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateClassroomScreen()),
          );
          if (created == true) {
            ref.read(teacherControllerProvider.notifier).loadClassrooms();
          }
        },
        backgroundColor: const Color(0xFF43e97b),
        foregroundColor: Colors.white,
        elevation: 6,
        icon: Icon(Iconsax.add, size: 20.sp),
        label: Text(
          'Create Classroom',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isTeacher) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(40.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(40.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF43e97b).withValues(alpha: 0.12),
                      const Color(0xFF38f9d7).withValues(alpha: 0.08),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Iconsax.buildings5,
                  size: 64.sp,
                  color: const Color(0xFF43e97b),
                ),
              ),
              SizedBox(height: 32.h),
              Text(
                isTeacher
                    ? 'No classrooms created or joined'
                    : 'No classrooms joined yet',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textMain,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              Text(
                isTeacher
                    ? 'Create or join a classroom to begin collaborating.'
                    : 'Your classrooms will appear here!',
                style: TextStyle(
                  fontSize: 15.sp,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassroomCard(Map<String, dynamic> classroom, bool isTeacher) {
    final userRole = classroom['user_role'] ?? '';
    final isCreator = userRole == 'teacher';

    final colors = [
      const Color(0xFF667eea),
      const Color(0xFF43e97b),
      const Color(0xFFfa709a),
      const Color(0xFFfee140),
    ];
    final color = colors[classroom.hashCode % colors.length];

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.12),
            color.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 15.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openClassroom(classroom, isTeacher),
          borderRadius: BorderRadius.circular(20.r),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color, color.withValues(alpha: 0.8)],
                        ),
                        borderRadius: BorderRadius.circular(14.r),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.3),
                            blurRadius: 10.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Icon(
                        Iconsax.buildings5,
                        color: Colors.white,
                        size: 26.sp,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            classroom['name'] ?? 'Classroom',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textMain,
                            ),
                          ),
                          if (classroom['description'] != null &&
                              classroom['description']
                                  .toString()
                                  .trim()
                                  .isNotEmpty) ...[
                            SizedBox(height: 6.h),
                            Text(
                              classroom['description'],
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (isTeacher)
                      Container(
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: PopupMenuButton(
                          onSelected: (value) => _handleClassroomAction(
                              value, classroom, isTeacher),
                          icon: Icon(
                            Iconsax.more,
                            color: color,
                            size: 20.sp,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'invite',
                              child: Row(
                                children: [
                                  Icon(Iconsax.user_add, size: 16.sp),
                                  SizedBox(width: 10.w),
                                  const Text('Generate Invite'),
                                ],
                              ),
                            ),
                            if (isCreator) ...[
                              PopupMenuItem(
                                value: 'manage',
                                child: Row(
                                  children: [
                                    Icon(Iconsax.setting_2, size: 16.sp),
                                    SizedBox(width: 10.w),
                                    const Text('Manage'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Iconsax.trash,
                                        size: 16.sp, color: AppColors.error),
                                    SizedBox(width: 10.w),
                                    Text('Delete',
                                        style:
                                            TextStyle(color: AppColors.error)),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            (userRole == 'teacher'
                                    ? AppColors.success
                                    : AppColors.info)
                                .withValues(alpha: 0.15),
                            (userRole == 'teacher'
                                    ? AppColors.success
                                    : AppColors.info)
                                .withValues(alpha: 0.08),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: (userRole == 'teacher'
                                  ? AppColors.success
                                  : AppColors.info)
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            userRole == 'teacher'
                                ? Iconsax.teacher
                                : Iconsax.user,
                            color: userRole == 'teacher'
                                ? AppColors.success
                                : AppColors.info,
                            size: 12.sp,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            userRole == 'teacher'
                                ? (isCreator
                                    ? 'Created by you'
                                    : 'Joined as teacher')
                                : 'Student',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: userRole == 'teacher'
                                  ? AppColors.success
                                  : AppColors.info,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          'Tap to open',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Icon(
                          Iconsax.arrow_right_3,
                          color: color,
                          size: 14.sp,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleClassroomAction(
      String action, Map<String, dynamic> classroom, bool isTeacher) {
    switch (action) {
      case 'invite':
        _showInviteDialog(classroom);
        break;
      case 'manage':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Classroom management coming soon!'),
            backgroundColor: AppColors.info,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        );
        break;
      case 'delete':
        _showDeleteClassroomConfirmation(classroom);
        break;
      case 'details':
        _openClassroom(classroom, isTeacher);
        break;
    }
  }

  void _showDeleteClassroomConfirmation(Map<String, dynamic> classroom) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.error,
                    AppColors.error.withValues(alpha: 0.8)
                  ],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Iconsax.warning_2, color: Colors.white, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            const Text('Delete Classroom'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${classroom['name']}"?\n\nThis will permanently remove all subjects, content, and members.',
          style: TextStyle(fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await ref
                  .read(teacherControllerProvider.notifier)
                  .deleteClassroom(classroom['id']);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Iconsax.tick_circle,
                            color: Colors.white, size: 18.sp),
                        SizedBox(width: 12.w),
                        Text('${classroom['name']} deleted successfully!'),
                      ],
                    ),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                );
                ref.read(teacherControllerProvider.notifier).loadClassrooms();
              } else if (mounted) {
                final teacherState = ref.read(teacherControllerProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Failed to delete: ${teacherState.errorMessage ?? "Unknown error"}'),
                    backgroundColor: AppColors.error,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showInviteDialog(Map<String, dynamic> classroom) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.success,
                    AppColors.success.withValues(alpha: 0.8)
                  ],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Iconsax.user_add, color: Colors.white, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            Text(
              'Generate Invite',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Get the invite code for this classroom:',
              style: TextStyle(fontSize: 14.sp),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(context);
                await _generateInviteCode(classroom['id']);
              },
              icon: Icon(Iconsax.copy, size: 16.sp),
              label: const Text('Generate Invite Code'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _generateInviteCode(int classroomId) async {
    final code = await ref
        .read(teacherControllerProvider.notifier)
        .generateInviteCode(classroomId: classroomId);

    if (code != null && mounted) {
      _showInviteCodeResult(code);
    } else if (mounted) {
      final teacherState = ref.read(teacherControllerProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed: ${teacherState.errorMessage}'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
    }
  }

  void _showInviteCodeResult(String code) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.success,
                    AppColors.success.withValues(alpha: 0.8)
                  ],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Iconsax.copy, color: Colors.white, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            const Expanded(child: Text('Classroom Invite Code')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Share this code with anyone you want to join as a teacher.',
              style: TextStyle(fontSize: 14.sp),
            ),
            SizedBox(height: 16.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.success.withValues(alpha: 0.15),
                    AppColors.success.withValues(alpha: 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: Text(
                code,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.success,
                  letterSpacing: 2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                Text('Close', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Iconsax.tick_circle,
                            color: Colors.white, size: 18.sp),
                        SizedBox(width: 12.w),
                        const Text('Code copied to clipboard!'),
                      ],
                    ),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: const Text('Copy Code'),
          ),
        ],
      ),
    );
  }

  void _openClassroom(Map<String, dynamic> classroom, bool isTeacher) async {
    if (isTeacher) {
      await ref
          .read(teacherControllerProvider.notifier)
          .loadClassroomSubjects(classroom['id']);
    } else {
      await ref
          .read(studentControllerProvider.notifier)
          .selectClassroom(classroom['id']);
    }

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => UnifiedClassroomDetailScreen(
            classroom: classroom,
            isTeacher: isTeacher,
          ),
        ),
      );
    }
  }
}
