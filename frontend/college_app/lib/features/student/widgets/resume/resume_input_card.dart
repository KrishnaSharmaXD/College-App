import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';

class ResumeInputCard extends StatelessWidget {
  final bool isAnalyzing;
  final Animation<double> pulseAnimation;

  const ResumeInputCard({
    super.key,
    required this.isAnalyzing,
    required this.pulseAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF59E0B).withValues(alpha: 0.12),
            const Color(0xFFF97316).withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
            blurRadius: 20.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: isAnalyzing ? pulseAnimation.value : 1.0,
                child: Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFF97316)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFF59E0B).withValues(alpha: 0.4),
                        blurRadius: 20.r,
                        spreadRadius: 4.r,
                      ),
                    ],
                  ),
                  child: Icon(
                    Iconsax.document_text5,
                    color: Colors.white,
                    size: 40.sp,
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 20.h),
          Text(
            'AI Resume Analysis',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.textMain,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            'Get instant feedback and improve your resume with AI-powered insights',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          _buildFeatureRow(
            icon: Iconsax.chart,
            text: 'ATS Score Analysis',
            color: Color(0xFF10B981),
          ),
          SizedBox(height: 12.h),
          _buildFeatureRow(
            icon: Iconsax.edit_2,
            text: 'Content Improvement',
            color: Color(0xFF6366F1),
          ),
          SizedBox(height: 12.h),
          _buildFeatureRow(
            icon: Iconsax.cpu,
            text: 'AI-Powered Suggestions',
            color: Color(0xFFF59E0B),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(icon, color: color, size: 16.sp),
        ),
        SizedBox(width: 10.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textMain,
          ),
        ),
      ],
    );
  }
}
