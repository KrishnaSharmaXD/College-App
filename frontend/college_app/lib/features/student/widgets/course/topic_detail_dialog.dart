import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';

Future<void> showTopicDetailDialog(
  BuildContext context,
  Map<String, dynamic> topic,
  int topicNumber,
) async {
  await showDialog(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        constraints: BoxConstraints(maxWidth: 600.w, maxHeight: 700.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withValues(alpha: 0.2),
              blurRadius: 30.r,
              offset: Offset(0, 15.h),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(dialogContext, topic, topicNumber),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(24.w),
                    child: _buildContent(topic),
                  ),
                ),
                _buildFooter(dialogContext),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _buildHeader(BuildContext context, Map<String, dynamic> topic, int topicNumber) {
  final topicTitle = topic['topic_title'] ?? topic['title'] ?? 'Topic $topicNumber';
  
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(24.w),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                'TOPIC $topicNumber',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.close, color: Colors.white, size: 24.sp),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.2),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Text(
          topicTitle,
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.3,
          ),
        ),
      ],
    ),
  );
}

Widget _buildContent(Map<String, dynamic> topic) {
  final description = topic['description'] ?? 'No description available';
  final keyPoints = List<String>.from(topic['key_points'] ?? []);
  final duration = topic['duration'] ?? 'Unknown';
  final difficulty = topic['difficulty_level'] ?? topic['difficulty'] ?? 'Beginner';
  final resources = List<String>.from(topic['resources'] ?? []);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Overview Chips
      Wrap(
        spacing: 12.w,
        runSpacing: 12.h,
        children: [
          _buildInfoChip(Iconsax.clock, duration, const Color(0xFF6366F1)),
          _buildInfoChip(Iconsax.award, difficulty, const Color(0xFF8B5CF6)),
        ],
      ),
      
      SizedBox(height: 24.h),
      
      // Description Section
      _buildSectionTitle('📝 Overview', Iconsax.document_text),
      SizedBox(height: 12.h),
      Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xFF6366F1).withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.1)),
        ),
        child: Text(
          description,
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.textMain,
            height: 1.6,
          ),
        ),
      ),
      
      if (keyPoints.isNotEmpty) ...[
        SizedBox(height: 24.h),
        _buildSectionTitle('🎯 Key Points', Iconsax.tick_circle),
        SizedBox(height: 12.h),
        ...keyPoints.asMap().entries.map((entry) {
          return _buildKeyPointItem(entry.key + 1, entry.value);
        }).toList(),
      ],
      
      if (resources.isNotEmpty) ...[
        SizedBox(height: 24.h),
        _buildSectionTitle('📚 Resources', Iconsax.book_1),
        SizedBox(height: 12.h),
        ...resources.map((resource) {
          return _buildResourceItem(resource);
        }).toList(),
      ],
    ],
  );
}

Widget _buildSectionTitle(String title, IconData icon) {
  return Row(
    children: [
      Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)]),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, color: Colors.white, size: 16.sp),
      ),
      SizedBox(width: 12.w),
      Text(
        title,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w800,
          color: AppColors.textMain,
        ),
      ),
    ],
  );
}

Widget _buildInfoChip(IconData icon, String text, Color color) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16.sp),
        SizedBox(width: 8.w),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

Widget _buildKeyPointItem(int index, String point) {
  return Container(
    margin: EdgeInsets.only(bottom: 12.h),
    padding: EdgeInsets.all(14.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.15)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 8.r,
          offset: Offset(0, 2.h),
        ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28.w,
          height: 28.h,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)]),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Center(
            child: Text(
              '$index',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            point,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textMain,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildResourceItem(String resource) {
  return Container(
    margin: EdgeInsets.only(bottom: 10.h),
    padding: EdgeInsets.all(14.w),
    decoration: BoxDecoration(
      color: const Color(0xFF8B5CF6).withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(10.r),
      border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.2)),
    ),
    child: Row(
      children: [
        Icon(Iconsax.link, color: const Color(0xFF8B5CF6), size: 18.sp),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            resource,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.textMain,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Icon(Icons.arrow_forward_ios, color: const Color(0xFF8B5CF6), size: 12.sp),
      ],
    ),
  );
}

Widget _buildFooter(BuildContext context) {
  return Container(
    padding: EdgeInsets.all(20.w),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: Colors.grey.shade200)),
    ),
    child: SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.of(context).pop(),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6366F1),
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 14.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.tick_circle5, size: 20.sp),
            SizedBox(width: 10.w),
            Text(
              'Got it!',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ),
  );
}
