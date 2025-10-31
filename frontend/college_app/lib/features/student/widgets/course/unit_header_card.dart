import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';
import 'unit_info_chips.dart';

class UnitHeaderCard extends StatelessWidget {
  final Map<String, dynamic> unit;
  final int unitNumber;
  
  const UnitHeaderCard({
    super.key,
    required this.unit,
    required this.unitNumber,
  });

  @override
  Widget build(BuildContext context) {
    final topics = List<Map<String, dynamic>>.from(unit['topics'] ?? []);
    final unitTitle = unit['unit_title'] ?? unit['title'] ?? 'Unit $unitNumber';
    final description = unit['description'] ?? 'No description available';
    final duration = unit['duration'] ?? 'Unknown';
    final difficulty = unit['difficulty_level'] ?? unit['difficulty'] ?? 'Beginner';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white.withValues(alpha: 0.15), Colors.white.withValues(alpha: 0.05)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    'UNIT $unitNumber',
                    style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  unitTitle,
                  style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w900, color: Colors.white, height: 1.2),
                ),
                SizedBox(height: 16.h),
                Text(
                  description,
                  style: TextStyle(fontSize: 14.sp, color: Colors.white.withValues(alpha: 0.9), height: 1.5),
                ),
                SizedBox(height: 20.h),
                UnitInfoChips(
                  duration: duration,
                  difficulty: difficulty,
                  topicsCount: topics.length,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
