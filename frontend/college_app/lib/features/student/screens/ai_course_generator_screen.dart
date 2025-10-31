import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../providers/student_providers.dart';
import 'course_input_screen.dart';
import 'course_content_screen.dart';

class AICourseGeneratorScreen extends ConsumerStatefulWidget {
  const AICourseGeneratorScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AICourseGeneratorScreen> createState() =>
      _AICourseGeneratorScreenState();
}

class _AICourseGeneratorScreenState extends ConsumerState<AICourseGeneratorScreen>
    with SingleTickerProviderStateMixin {
  bool hasInitialized = false;
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat(reverse: true);
    
    Future.delayed(Duration.zero, () {
      if (mounted && !hasInitialized) {
        _loadMyCourses();
        hasInitialized = true;
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadMyCourses() async {
    await ref.read(studentControllerProvider.notifier).loadMyCourses();
  }

  @override
  Widget build(BuildContext context) {
    final myCourses = ref.watch(myCoursesProvider) ?? [];
    final isLoading = ref.watch(studentLoadingProvider);
    final error = ref.watch(studentErrorProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Column(
        children: [
          // Stunning Custom AppBar
          _buildCustomAppBar(),
          
          // Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadMyCourses,
              color: const Color(0xFF6366F1),
              child: isLoading && myCourses.isEmpty
                  ? Center(
                      child: CircularProgressIndicator(
                        color: const Color(0xFF6366F1),
                        strokeWidth: 3,
                      ),
                    )
                  : CustomScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        // Generate Button
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(20.w),
                            child: _buildGenerateButton(),
                          ),
                        ),
                        
                        // Error Display
                        if (error != null)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.w),
                              child: Container(
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: AppColors.error.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Iconsax.info_circle,
                                        color: AppColors.error, size: 20.sp),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Text(
                                        error,
                                        style: TextStyle(
                                          color: AppColors.error,
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        
                        if (error != null) SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                        
                        // Section Header
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8.w),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                                    ),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Icon(Iconsax.book5,
                                      color: Colors.white, size: 18.sp),
                                ),
                                SizedBox(width: 12.w),
                                Text(
                                  'My AI Generated Courses',
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textMain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                        
                        // Courses List
                        myCourses.isEmpty
                            ? SliverFillRemaining(child: _buildEmptyState())
                            : SliverPadding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                sliver: SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final course = myCourses[index];
                                      return Padding(
                                        padding: EdgeInsets.only(bottom: 16.h),
                                        child: _buildCourseCard(course),
                                      );
                                    },
                                    childCount: myCourses.length,
                                  ),
                                ),
                              ),
                        
                        SliverToBoxAdapter(child: SizedBox(height: 40.h)),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomAppBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              // Back Button
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(12.r),
                    child: Padding(
                      padding: EdgeInsets.all(10.w),
                      child: Icon(Icons.arrow_back, color: Colors.white, size: 20.sp),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              
              // AI Icon with Pulse Animation
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(14.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.3),
                            blurRadius: 15.r,
                            spreadRadius: 2.r,
                          ),
                        ],
                      ),
                      child: Icon(Iconsax.cpu5, color: Colors.white, size: 22.sp),
                    ),
                  );
                },
              ),
              SizedBox(width: 14.w),
              
              // Title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Course Generator',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'AI-Powered Learning',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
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

  Widget _buildGenerateButton() {
    return Container(
      width: double.infinity,
      height: 64.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.4),
            blurRadius: 15.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _navigateToGenerator,
          borderRadius: BorderRadius.circular(18.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(Iconsax.magic_star,
                      color: Colors.white, size: 20.sp),
                ),
                SizedBox(width: 14.w),
                Text(
                  '🚀 Generate New Course',
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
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
                    const Color(0xFF6366F1).withValues(alpha: 0.12),
                    const Color(0xFF8B5CF6).withValues(alpha: 0.08),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.book5,
                size: 64.sp,
                color: const Color(0xFF6366F1),
              ),
            ),
            SizedBox(height: 32.h),
            Text(
              'No Courses Yet',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.textMain,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'Tap "Generate New Course" to create your first\nAI-powered learning path!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.sp,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> course) {
    // ✅ Keep original logic
    print('🔍 Course: ${course['course_title']}');
    print('   is_generating: ${course['is_generating']}');
    print('   notes_generated: ${course['notes_generated']}');

    final bool notesReady =
        course['notes_generated'] == true || course['notes_generated'] == 1;
    final bool isGenerating = !notesReady;

    print('   ✅ Computed: isGenerating=$isGenerating, notesReady=$notesReady');

    List<Color> gradientColors = notesReady
        ? _getCardGradient(course['difficulty_level'])
        : [Colors.grey[400]!, Colors.grey[500]!];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [gradientColors[0], gradientColors[1]],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withValues(alpha: 0.4),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Stack(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  if (!notesReady) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Iconsax.clock, color: Colors.white, size: 18.sp),
                            SizedBox(width: 12.w),
                            const Expanded(
                              child: Text('⏳ Course is still generating. Please wait...'),
                            ),
                          ],
                        ),
                        backgroundColor: const Color(0xFFF59E0B),
                        duration: const Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    );
                  } else {
                    _openCourse(course);
                  }
                },
                borderRadius: BorderRadius.circular(24.r),
                child: Opacity(
                  opacity: notesReady ? 1.0 : 0.85,
                  child: Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                course['course_title'] ?? 'Untitled Course',
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.3,
                                ),
                              ),
                            ),
                            SizedBox(width: 50.w),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        
                        // Status Badge
                        if (!notesReady)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 16.w,
                                  height: 16.h,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Text(
                                  'Generating content...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 8.r,
                                  offset: Offset(0, 2.h),
                                ),
                              ],
                            ),
                            child: Text(
                              course['difficulty_level'] ?? 'Beginner',
                              style: TextStyle(
                                color: gradientColors[1],
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        
                        SizedBox(height: 14.h),
                        
                        Text(
                          course['description'] ?? 'No description available',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.95),
                            fontSize: 14.sp,
                            height: 1.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        SizedBox(height: 18.h),
                        
                        if (!notesReady)
                          Container(
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              children: [
                                Icon(Iconsax.info_circle,
                                    color: Colors.white, size: 16.sp),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    'Notes will be ready in 1-2 minutes.\nPull down to refresh.',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.95),
                                      fontSize: 12.sp,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Icon(Iconsax.clock,
                                    color: Colors.white, size: 16.sp),
                              ),
                              SizedBox(width: 10.w),
                              Text(
                                course['total_duration'] ?? 'Unknown',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 18.h),
                          
                          // Progress Bar
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Progress',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontSize: 13.sp,
                                    ),
                                  ),
                                  Text(
                                    '${course['progress_percentage']?.toInt() ?? 0}%',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10.h),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10.r),
                                child: LinearProgressIndicator(
                                  value: (course['progress_percentage'] ?? 0) / 100,
                                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                                  minHeight: 10.h,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Delete Button
            if (notesReady)
              Positioned(
                top: 16.h,
                right: 16.w,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 10.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _showDeleteConfirmation(course),
                      borderRadius: BorderRadius.circular(50.r),
                      child: Padding(
                        padding: EdgeInsets.all(10.w),
                        child: Icon(Iconsax.trash,
                            color: AppColors.error, size: 20.sp),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ✅ Keep all original methods unchanged
  void _showDeleteConfirmation(Map<String, dynamic> course) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(28.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.error.withValues(alpha: 0.2),
                blurRadius: 30.r,
                offset: Offset(0, 15.h),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.error, const Color(0xFFF87171)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Iconsax.trash,
                    color: Colors.white, size: 36.sp),
              ),
              SizedBox(height: 24.h),
              Text(
                'Delete Course?',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textMain,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'This will permanently delete "${course['course_title']}". This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 28.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        side: BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await _deleteCourse(course['id']);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteCourse(int courseId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(color: const Color(0xFF6366F1)),
      ),
    );

    try {
      final success = await ref
          .read(studentControllerProvider.notifier)
          .deleteCourse(courseId);

      if (mounted) Navigator.pop(context);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Iconsax.tick_circle, color: Colors.white, size: 20.sp),
                SizedBox(width: 12.w),
                const Text('Course deleted successfully'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete course: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  List<Color> _getCardGradient(String? difficulty) {
    switch (difficulty?.toLowerCase()) {
      case 'beginner':
        return [const Color(0xFF43e97b), const Color(0xFF38f9d7)];
      case 'intermediate':
        return [const Color(0xFFfa709a), const Color(0xFFfee140)];
      case 'advanced':
        return [const Color(0xFFf093fb), const Color(0xFFf5576c)];
      default:
        return [const Color(0xFF667eea), const Color(0xFF764ba2)];
    }
  }

  void _navigateToGenerator() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CourseInputScreen()),
    );
  }

  void _openCourse(Map<String, dynamic> course) {
    final courseId = course['id'] as int?;
    final courseTitle = course['course_title'] as String? ?? 'Untitled Course';

    if (courseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Course ID not available'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseContentScreen(
          courseId: courseId,
          courseTitle: courseTitle,
        ),
      ),
    );
  }
}
