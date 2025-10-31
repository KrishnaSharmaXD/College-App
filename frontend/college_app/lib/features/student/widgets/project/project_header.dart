import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/theme/colors.dart';

class ProjectHeader extends StatelessWidget {
  final String title;
  final int count;
  final bool isMyProjects;
  
  const ProjectHeader({
    super.key,
    required this.title,
    required this.count,
    required this.isMyProjects,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isMyProjects 
                ? [AppColors.primary, AppColors.success] 
                : [AppColors.purple, AppColors.pink],
            ),
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: (isMyProjects ? AppColors.primary : AppColors.purple).withValues(alpha: 0.3),
                blurRadius: 10.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Icon(
            isMyProjects ? Iconsax.folder_25 : Iconsax.discover,
            color: Colors.white,
            size: 20.sp,
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textMain,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                '$count ${count == 1 ? 'project' : 'projects'}',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
