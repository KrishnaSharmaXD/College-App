import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

class UnitInfoChips extends StatelessWidget {
  final String duration;
  final String difficulty;
  final int topicsCount;
  
  const UnitInfoChips({
    super.key,
    required this.duration,
    required this.difficulty,
    required this.topicsCount,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12.w,
      runSpacing: 12.h,
      children: [
        _buildChip(Iconsax.clock, duration),
        _buildChip(Iconsax.award, difficulty),
        _buildChip(Iconsax.book, '$topicsCount ${topicsCount == 1 ? 'Topic' : 'Topics'}'),
      ],
    );
  }

  Widget _buildChip(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16.sp),
          SizedBox(width: 6.w),
          Text(text, style: TextStyle(color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
