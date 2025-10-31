import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../providers/student_providers.dart';
import '../widgets/resume/resume_input_card.dart';
import '../widgets/resume/resume_score_card.dart';
import '../widgets/resume/resume_section_card.dart';

class StudentAIResumeScreen extends ConsumerStatefulWidget {
  const StudentAIResumeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<StudentAIResumeScreen> createState() => _StudentAIResumeScreenState();
}

class _StudentAIResumeScreenState extends ConsumerState<StudentAIResumeScreen>
    with SingleTickerProviderStateMixin {
  final _jobRoleController = TextEditingController();
  final _resumeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _hasResults = false;
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;
  Map<String, dynamic> _aiResults = {};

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
  }

  @override
  void dispose() {
    _jobRoleController.dispose();
    _resumeController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _analyzeResumeWithAI() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final success = await ref.read(studentControllerProvider.notifier).analyzeResume(
            jobRole: _jobRoleController.text.trim(),
            resumeContent: _resumeController.text.trim(),
          );

      if (success && mounted) {
        final analysisResult = ref.read(resumeAnalysisProvider);
        if (analysisResult != null) {
          setState(() {
            _aiResults = analysisResult;
            _hasResults = true;
          });
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Iconsax.cpu, color: Colors.white, size: 18.sp),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'Analysis Complete! Score: ${analysisResult['overall_score']?.toStringAsFixed(1)}/10',
                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                backgroundColor: AppColors.success,
                duration: const Duration(seconds: 3),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
        );
      }
    }
  }

  Color _getScoreColor(double score) {
    if (score >= 8.0) return AppColors.success;
    if (score >= 6.0) return const Color(0xFFF59E0B);
    return AppColors.error;
  }

  String _getScoreText(double score) {
    if (score >= 8.0) return 'Excellent Resume!';
    if (score >= 6.0) return 'Good, needs improvement';
    return 'Needs significant work';
  }

  @override
  Widget build(BuildContext context) {
    final isAnalyzing = ref.watch(resumeAnalyzingProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Column(
        children: [
          // Stunning Custom AppBar
          _buildCustomAppBar(),
          
          // Content
          Expanded(
            child: _hasResults ? _buildResultsView() : _buildInputView(isAnalyzing),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomAppBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF59E0B),
            const Color(0xFFF97316),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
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
                      child: Icon(Iconsax.document_text5, color: Colors.white, size: 22.sp),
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
                      'Resume Analyzer',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'AI-Powered Insights',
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

  Widget _buildInputView(bool isAnalyzing) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Hero Header Card
            ResumeInputCard(
              isAnalyzing: isAnalyzing,
              pulseAnimation: _pulseAnimation,
            ),
            
            SizedBox(height: 32.h),
            
            // Job Role Input
            _buildJobRoleInput(isAnalyzing),
            
            SizedBox(height: 24.h),
            
            // Resume Content Input
            _buildResumeInput(isAnalyzing),
            
            SizedBox(height: 32.h),
            
            // Analyze Button
            _buildAnalyzeButton(isAnalyzing),
            
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildJobRoleInput(bool isAnalyzing) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFF97316)],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                '1',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              'Target Job Role',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textMain,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: TextFormField(
            controller: _jobRoleController,
            enabled: !isAnalyzing,
            style: TextStyle(fontSize: 15.sp, color: AppColors.textMain),
            decoration: InputDecoration(
              hintText: 'e.g., Senior Software Engineer, Data Scientist',
              hintStyle: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary.withValues(alpha: 0.6)),
              prefixIcon: Icon(Iconsax.briefcase, color: Color(0xFFF59E0B), size: 20.sp),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(18.w),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please enter job role';
              if (value.length < 3) return 'Too short';
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResumeInput(bool isAnalyzing) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFF97316)],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                '2',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              'Paste Resume Content',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textMain,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: TextFormField(
            controller: _resumeController,
            enabled: !isAnalyzing,
            maxLines: 12,
            style: TextStyle(fontSize: 14.sp, color: AppColors.textMain, height: 1.6),
            decoration: InputDecoration(
              hintText: 'Paste your resume here...\n\n• Professional Summary\n• Work Experience\n• Education\n• Skills\n• Projects',
              hintStyle: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary.withValues(alpha: 0.5)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(20.w),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please paste resume';
              if (value.length < 200) return 'Resume too short (min 200 chars)';
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyzeButton(bool isAnalyzing) {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        gradient: isAnalyzing
            ? LinearGradient(colors: [Colors.grey, Colors.grey])
            : LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFF97316)]),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: isAnalyzing
            ? []
            : [
                BoxShadow(
                  color: Color(0xFFF59E0B).withValues(alpha: 0.4),
                  blurRadius: 15.r,
                  offset: Offset(0, 6.h),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isAnalyzing ? null : _analyzeResumeWithAI,
          borderRadius: BorderRadius.circular(16.r),
          child: Center(
            child: isAnalyzing
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20.w,
                        height: 20.h,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        'AI Analyzing...',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Iconsax.cpu5, color: Colors.white, size: 22.sp),
                      SizedBox(width: 12.w),
                      Text(
                        'Analyze with AI',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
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

  Widget _buildResultsView() {
    final overallScore = _aiResults['overall_score']?.toDouble() ?? 0.0;
    final keySuggestions = List<String>.from(_aiResults['key_suggestions'] ?? []);
    final skillsToAdd = List<String>.from(_aiResults['skills_to_add'] ?? []);
    final atsScore = _aiResults['ats_score'] ?? 0;
    final rewrittenSummary = _aiResults['rewritten_summary'] ?? '';
    final improvedBulletPoints = List<String>.from(_aiResults['improved_bullet_points'] ?? []);
    final strengths = List<String>.from(_aiResults['strengths'] ?? []);
    final improvements = List<String>.from(_aiResults['areas_for_improvement'] ?? []);

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          // Back Button
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _hasResults = false;
                  _aiResults.clear();
                });
                ref.read(studentControllerProvider.notifier).clearResumeAnalysis();
              },
              icon: Icon(Iconsax.arrow_left, color: Color(0xFFF59E0B), size: 18.sp),
              label: Text(
                'Analyze Another Resume',
                style: TextStyle(
                  color: Color(0xFFF59E0B),
                  fontWeight: FontWeight.bold,
                  fontSize: 15.sp,
                ),
              ),
            ),
          ),
          
          SizedBox(height: 16.h),
          
          // Score Card
          ResumeScoreCard(
            overallScore: overallScore,
            atsScore: atsScore,
            scoreColor: _getScoreColor(overallScore),
            scoreText: _getScoreText(overallScore),
          ),
          
          SizedBox(height: 24.h),
          
          // Key Suggestions
          if (keySuggestions.isNotEmpty)
            ResumeSectionCard(
              title: 'Key Improvements',
              icon: Iconsax.cpu2,
              color: Color(0xFF10B981),
              children: keySuggestions.map((s) => _buildSuggestionItem(s, Color(0xFF10B981))).toList(),
            ),
          
          SizedBox(height: 20.h),
          
          // Rewritten Summary
          if (rewrittenSummary.isNotEmpty)
            ResumeSectionCard(
              title: 'AI-Enhanced Summary',
              icon: Iconsax.edit,
              color: Color(0xFF6366F1),
              children: [_buildSummaryBox(rewrittenSummary)],
            ),
          
          SizedBox(height: 20.h),
          
          // Improved Bullets
          if (improvedBulletPoints.isNotEmpty)
            ResumeSectionCard(
              title: 'Enhanced Bullets',
              icon: Iconsax.tick_square,
              color: Color(0xFF14B8A6),
              children: improvedBulletPoints.map((b) => _buildBulletItem(b)).toList(),
            ),
          
          SizedBox(height: 20.h),
          
          // Skills to Add
          if (skillsToAdd.isNotEmpty)
            ResumeSectionCard(
              title: 'Recommended Skills',
              icon: Iconsax.code,
              color: Color(0xFFF59E0B),
              children: [_buildSkillsChips(skillsToAdd)],
            ),
          
          SizedBox(height: 20.h),
          
          // Strengths
          if (strengths.isNotEmpty)
            ResumeSectionCard(
              title: 'Current Strengths',
              icon: Iconsax.shield_tick,
              color: Color(0xFF10B981),
              children: strengths.map((s) => _buildSuggestionItem(s, Color(0xFF10B981))).toList(),
            ),
          
          SizedBox(height: 20.h),
          
          // Improvements
          if (improvements.isNotEmpty)
            ResumeSectionCard(
              title: 'Areas to Improve',
              icon: Iconsax.information,
              color: AppColors.error,
              children: improvements.map((i) => _buildSuggestionItem(i, AppColors.error)).toList(),
            ),
          
          SizedBox(height: 40.h),
        ],
      ),
    );
  }

  Widget _buildSuggestionItem(String text, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Iconsax.tick_circle, color: color, size: 18.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14.sp, color: AppColors.textMain, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBox(String summary) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Color(0xFF6366F1).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Color(0xFF6366F1).withValues(alpha: 0.2)),
      ),
      child: Text(
        summary,
        style: TextStyle(fontSize: 15.sp, color: AppColors.textMain, height: 1.6),
      ),
    );
  }

  Widget _buildBulletItem(String bullet) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color(0xFF14B8A6).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6.w,
            height: 6.h,
            margin: EdgeInsets.only(top: 8.h),
            decoration: BoxDecoration(
              color: Color(0xFF14B8A6),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              bullet,
              style: TextStyle(fontSize: 14.sp, color: AppColors.textMain, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsChips(List<String> skills) {
    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      children: skills.map((skill) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF59E0B), Color(0xFFF97316)],
            ),
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: Color(0xFFF59E0B).withValues(alpha: 0.3),
                blurRadius: 8.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Text(
            skill,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      }).toList(),
    );
  }
}
