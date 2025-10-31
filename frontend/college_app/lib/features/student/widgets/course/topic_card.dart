import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';

class TopicCard extends StatelessWidget {
  final Map<String, dynamic> topic;
  final int topicNumber;
  final VoidCallback onTap;
  
  const TopicCard({
    super.key,
    required this.topic,
    required this.topicNumber,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final topicTitle = topic['topic_title'] ?? topic['title'] ?? 'Topic $topicNumber';

    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 15.r, offset: Offset(0, 4.h)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: EdgeInsets.all(18.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white.withValues(alpha: 0.95), const Color(0xFF6366F1).withValues(alpha: 0.02)],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44.w,
                      height: 44.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)]),
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(color: const Color(0xFF6366F1).withValues(alpha: 0.3), blurRadius: 8.r, offset: Offset(0, 4.h)),
                        ],
                      ),
                      child: Center(
                        child: Text('$topicNumber', style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w900)),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Text(topicTitle, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700, color: AppColors.textMain)),
                    ),
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(Icons.arrow_forward_ios, color: const Color(0xFF6366F1), size: 14.sp),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
