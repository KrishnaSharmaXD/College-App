import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../../features/auth/auth_providers.dart';
import '../../features/student/providers/student_providers.dart';
import '../../features/teacher/providers/teacher_providers.dart';
import '../../../shared/screens/unified_subject_detail_screen.dart';
import 'classroom_circulars_screen.dart';

class UnifiedClassroomDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> classroom;
  final bool isTeacher;

  const UnifiedClassroomDetailScreen({
    Key? key,
    required this.classroom,
    required this.isTeacher,
  }) : super(key: key);

  @override
  ConsumerState<UnifiedClassroomDetailScreen> createState() =>
      _UnifiedClassroomDetailScreenState();
}

class _UnifiedClassroomDetailScreenState
    extends ConsumerState<UnifiedClassroomDetailScreen>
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
      if (widget.isTeacher) {
        ref
            .read(teacherControllerProvider.notifier)
            .loadClassroomSubjects(widget.classroom['id']);
        ref
            .read(teacherControllerProvider.notifier)
            .loadClassroomCirculars(widget.classroom['id']);
      } else {
        ref
            .read(studentControllerProvider.notifier)
            .selectClassroom(widget.classroom['id']);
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
    final userRole = widget.classroom['user_role'] ?? '';
    final isCreator = userRole == 'teacher';
    
    final subjects = widget.isTeacher
        ? ref.watch(teacherControllerProvider.select((s) => s.subjects)) ?? []
        : ref.watch(classroomSubjectsProvider) ?? [];
    
    final circulars = widget.isTeacher
        ? ref.watch(teacherControllerProvider.select((s) => s.circulars)) ?? []
        : ref.watch(classroomCircularsProvider) ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(isCreator),
          Expanded(
            child: FadeTransition(
              opacity: _animationController,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildClassroomHeader(subjects.length, isCreator),
                    SizedBox(height: 24.h),
                    _buildCircularsSection(circulars),
                    SizedBox(height: 24.h),
                    _buildSubjectsSection(subjects, isCreator),
                    SizedBox(height: 100.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isCreator) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF667eea),
            const Color(0xFF764ba2),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withValues(alpha: 0.3),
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
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      if (!widget.isTeacher) {
                        ref
                            .read(studentControllerProvider.notifier)
                            .clearSelectedClassroom();
                      }
                      Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(12.r),
                    child: Padding(
                      padding: EdgeInsets.all(10.w),
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.classroom['name'] ?? 'Classroom',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Icon(
                          widget.isTeacher
                              ? (isCreator ? Iconsax.star5 : Iconsax.teacher)
                              : Iconsax.user,
                          color: Colors.white.withValues(alpha: 0.9),
                          size: 12.sp,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          widget.isTeacher
                              ? (isCreator ? 'Creator' : 'Teacher')
                              : 'Student',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassroomHeader(int subjectCount, bool isCreator) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF667eea).withValues(alpha: 0.15),
            const Color(0xFF764ba2).withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: const Color(0xFF667eea).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withValues(alpha: 0.2),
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
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF667eea).withValues(alpha: 0.3),
                      blurRadius: 10.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Icon(
                  Iconsax.buildings5,
                  color: Colors.white,
                  size: 32.sp,
                ),
              ),
              SizedBox(width: 20.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.classroom['name'] ?? 'Classroom',
                      style: TextStyle(
                        color: AppColors.textMain,
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if ((widget.classroom['description'] ?? '').toString().trim().isNotEmpty) ...[
                      SizedBox(height: 6.h),
                      Text(
                        widget.classroom['description'],
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14.sp,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 8.h,
            children: [
              _buildStatChip(
                icon: Iconsax.book5,
                label: '$subjectCount Subject${subjectCount != 1 ? 's' : ''}',
                color: const Color(0xFF43e97b),
              ),
              _buildStatChip(
                icon: Iconsax.calendar5,
                label: 'Active',
                color: const Color(0xFFfa709a),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14.sp),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircularsSection(List<Map<String, dynamic>> circulars) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.info.withValues(alpha: 0.12),
            AppColors.info.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.info.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.info.withValues(alpha: 0.15),
            blurRadius: 15.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _openCircularsScreen,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.info,
                            AppColors.info.withValues(alpha: 0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.info.withValues(alpha: 0.3),
                            blurRadius: 10.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Icon(
                        Iconsax.notification5,
                        color: Colors.white,
                        size: 24.sp,
                      ),
                    ),
                    SizedBox(width: 20.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Circulars & Announcements',
                            style: TextStyle(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textMain,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            circulars.isEmpty
                                ? 'No circulars yet'
                                : '${circulars.length} circular${circulars.length != 1 ? 's' : ''} available',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Iconsax.arrow_right_3,
                      color: AppColors.info,
                      size: 18.sp,
                    ),
                  ],
                ),
                if (circulars.isNotEmpty) ...[
                  SizedBox(height: 16.h),
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: AppColors.info.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Iconsax.clock,
                          color: AppColors.info,
                          size: 14.sp,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'Latest: ${circulars.first['title'] ?? 'Untitled'}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.info,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectsSection(
      List<Map<String, dynamic>> subjects, bool isCreator) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Subjects',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.textMain,
              ),
            ),
            const Spacer(),
            if (isCreator)
              ElevatedButton.icon(
                onPressed: _showAddSubjectDialog,
                icon: Icon(Iconsax.add, size: 16.sp),
                label: const Text('Add Subject'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
              ),
          ],
        ),
        SizedBox(height: 16.h),
        if (subjects.isEmpty) ...[
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(40.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.success.withValues(alpha: 0.08),
                  AppColors.success.withValues(alpha: 0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: AppColors.success.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.success.withValues(alpha: 0.15),
                        AppColors.success.withValues(alpha: 0.08),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Iconsax.book5,
                    color: AppColors.success,
                    size: 48.sp,
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  'No subjects available',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textMain,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  isCreator
                      ? 'Add the first subject to get started'
                      : 'Subjects will appear here once teachers add them',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (isCreator) ...[
                  SizedBox(height: 20.h),
                  ElevatedButton.icon(
                    onPressed: _showAddSubjectDialog,
                    icon: Icon(Iconsax.add, size: 18.sp),
                    label: const Text('Add First Subject'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ] else ...[
          ...subjects.map((subject) => _buildSubjectCard(subject)),
        ],
      ],
    );
  }

  Widget _buildSubjectCard(Map<String, dynamic> subject) {
    final currentUser = ref.read(currentUserProvider);
    final isSubjectCreator =
        widget.isTeacher && subject['teacher_id'] == currentUser?.id;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.success.withValues(alpha: 0.12),
            AppColors.success.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withValues(alpha: 0.15),
            blurRadius: 15.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openSubject(subject, isSubjectCreator),
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.success,
                        AppColors.success.withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.success.withValues(alpha: 0.3),
                        blurRadius: 10.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Icon(
                    Iconsax.book5,
                    color: Colors.white,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject['name'] ?? 'Subject',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textMain,
                        ),
                      ),
                      if (subject['description'] != null &&
                          subject['description'].toString().trim().isNotEmpty) ...[
                        SizedBox(height: 6.h),
                        Text(
                          subject['description'],
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: (isSubjectCreator
                                  ? AppColors.warning
                                  : AppColors.info)
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: (isSubjectCreator
                                    ? AppColors.warning
                                    : AppColors.info)
                                .withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isSubjectCreator ? Iconsax.star5 : Iconsax.user,
                              color: isSubjectCreator
                                  ? AppColors.warning
                                  : AppColors.info,
                              size: 10.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              isSubjectCreator ? 'Your subject' : 'Enrolled',
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: isSubjectCreator
                                    ? AppColors.warning
                                    : AppColors.info,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    if (widget.isTeacher)
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: PopupMenuButton(
                          onSelected: (value) =>
                              _handleSubjectAction(value, subject, isSubjectCreator),
                          icon: Icon(
                            Iconsax.more,
                            color: AppColors.success,
                            size: 20.sp,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          itemBuilder: (context) => [
                            if (isSubjectCreator) ...[
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Iconsax.edit, size: 16.sp),
                                    SizedBox(width: 10.w),
                                    const Text('Edit'),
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
                                        style: TextStyle(color: AppColors.error)),
                                  ],
                                ),
                              ),
                            ],
                            PopupMenuItem(
                              value: 'view',
                              child: Row(
                                children: [
                                  Icon(Iconsax.eye, size: 16.sp),
                                  SizedBox(width: 10.w),
                                  const Text('View'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: 8.h),
                    Icon(
                      Iconsax.arrow_right_3,
                      color: AppColors.success,
                      size: 16.sp,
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

  void _showAddSubjectDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final currentUser = ref.read(currentUserProvider);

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
                  colors: [AppColors.success, AppColors.success.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Iconsax.book5,
                color: Colors.white,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              'Add Subject',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Subject Name *',
                hintText: 'e.g., Python Programming',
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
                  borderSide: BorderSide(color: AppColors.success, width: 2),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: 'Description (Optional)',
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
                  borderSide: BorderSide(color: AppColors.success, width: 2),
                ),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isNotEmpty && currentUser != null) {
                Navigator.pop(context);
                
                final success = await ref
                    .read(teacherControllerProvider.notifier)
                    .createSubject(
                      classroomId: widget.classroom['id'],
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim().isEmpty
                          ? null
                          : descriptionController.text.trim(),
                      teacherId: currentUser.id,
                    );

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Iconsax.tick_circle, color: Colors.white, size: 18.sp),
                          SizedBox(width: 12.w),
                          Text('${nameController.text} added successfully!'),
                        ],
                      ),
                      backgroundColor: AppColors.success,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  );
                } else if (mounted) {
                  final teacherState = ref.read(teacherControllerProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed: ${teacherState.errorMessage ?? "Unknown error"}'),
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
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _handleSubjectAction(
      String action, Map<String, dynamic> subject, bool isCreator) {
    switch (action) {
      case 'edit':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Edit subject functionality coming soon!'),
            backgroundColor: AppColors.info,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        );
        break;
      case 'delete':
        if (isCreator) {
          _showDeleteSubjectDialog(subject);
        }
        break;
      case 'view':
        _openSubject(subject, isCreator);
        break;
    }
  }

  void _showDeleteSubjectDialog(Map<String, dynamic> subject) {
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
                  colors: [AppColors.error, AppColors.error.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Iconsax.warning_2, color: Colors.white, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            const Text('Delete Subject'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${subject['name']}"?\n\nThis will remove all content and materials.',
          style: TextStyle(fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              final success = await ref
                  .read(teacherControllerProvider.notifier)
                  .deleteSubject(
                    classroomId: widget.classroom['id'],
                    subjectId: subject['id'],
                  );

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Iconsax.tick_circle, color: Colors.white, size: 18.sp),
                        SizedBox(width: 12.w),
                        const Text('Subject deleted successfully!'),
                      ],
                    ),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                );
              } else if (mounted) {
                final teacherState = ref.read(teacherControllerProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed: ${teacherState.errorMessage ?? "Unknown error"}'),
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

  void _openCircularsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClassroomCircularsScreen(
          classroom: widget.classroom,
          isTeacher: widget.isTeacher,
        ),
      ),
    );
  }

  void _openSubject(Map<String, dynamic> subject, bool isCreator) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UnifiedSubjectDetailScreen(
          subject: subject,
          classroom: widget.classroom,
          isTeacher: widget.isTeacher,
          isCreator: isCreator,
        ),
      ),
    );
  }
}
