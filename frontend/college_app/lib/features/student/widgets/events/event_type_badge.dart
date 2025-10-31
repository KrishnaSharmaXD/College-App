import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

class EventTypeBadge extends StatelessWidget {
  final String eventType;
  
  const EventTypeBadge({super.key, required this.eventType});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getIcon(eventType), color: Colors.white, size: 14.sp),
          SizedBox(width: 6.w),
          Text(
            eventType.toUpperCase(),
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type.toLowerCase()) {
      case 'academic':
        return Iconsax.book;
      case 'sports':
        return Iconsax.cup;
      case 'cultural':
        return Iconsax.music;
      case 'workshop':
        return Iconsax.teacher;
      case 'tech':
        return Iconsax.code;
      default:
        return Iconsax.calendar;
    }
  }
}
