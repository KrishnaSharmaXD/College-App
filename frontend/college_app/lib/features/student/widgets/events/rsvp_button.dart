import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/theme/colors.dart';

class RSVPButton extends StatelessWidget {
  final bool hasRSVPed;
  final String? rsvpStatus; 
  final VoidCallback onPressed;

  const RSVPButton({
    super.key,
    required this.hasRSVPed,
    this.rsvpStatus, 
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor = AppColors.success;
    IconData statusIcon = Iconsax.tick_circle5;
    String statusText = 'Registered';

    if (hasRSVPed && rsvpStatus != null) {
      switch (rsvpStatus!.toLowerCase()) {
        case 'attending':
          statusColor = AppColors.success;
          statusIcon = Iconsax.tick_circle5;
          statusText = 'Attending';
          break;
        case 'maybe':
          statusColor = AppColors.warning;
          statusIcon = Iconsax.reserve;
          statusText = 'Maybe';
          break;
        case 'not_attending':
          statusColor = AppColors.error;
          statusIcon = Iconsax.close_circle;
          statusText = 'Not Attending';
          break;
      }
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: hasRSVPed
            ? null
            : const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF3B82F6)]),
        color: hasRSVPed ? statusColor.withValues(alpha: 0.12) : null, // 
        borderRadius: BorderRadius.circular(14.r),
        border: hasRSVPed ? Border.all(color: statusColor, width: 2) : null, // 
        boxShadow: hasRSVPed
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                  blurRadius: 10.r,
                  offset: Offset(0, 4.h),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed, // 
          borderRadius: BorderRadius.circular(14.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  hasRSVPed ? statusIcon : Iconsax.calendar_add, 
                  color: hasRSVPed ? statusColor : Colors.white,
                  size: 20.sp,
                ),
                SizedBox(width: 10.w),
                Text(
                  hasRSVPed ? statusText : 'Register Now', 
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: hasRSVPed ? statusColor : Colors.white,
                  ),
                ),
                if (hasRSVPed) ...[
                  SizedBox(width: 8.w),
                  Icon(
                    Iconsax.edit_2, 
                    color: statusColor,
                    size: 16.sp,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
