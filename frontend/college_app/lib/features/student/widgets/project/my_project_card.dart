import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';

class MyProjectCard extends StatefulWidget {
  final Map<String, dynamic> project;
  final Function(String action, Map<String, dynamic> project) onAction;
  
  const MyProjectCard({
    super.key,
    required this.project,
    required this.onAction,
  });

  @override
  State<MyProjectCard> createState() => _MyProjectCardState();
}

class _MyProjectCardState extends State<MyProjectCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final title = widget.project['title'] ?? 'Untitled Project';
    final description = widget.project['description'] ?? '';
    final techStack = widget.project['tech_stack'] ?? '';
    final maxMembers = widget.project['max_members'] ?? 0;
    final interests = List<Map<String, dynamic>>.from(widget.project['interests'] ?? []);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.1),
            blurRadius: 15.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary.withValues(alpha: 0.1), AppColors.success.withValues(alpha: 0.05)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF14B8A6)]),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Iconsax.star5, color: Colors.white, size: 12.sp),
                              SizedBox(width: 4.w),
                              Text('YOUR PROJECT', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.5)),
                            ],
                          ),
                        ),
                        const Spacer(),
                        PopupMenuButton<String>(
                          icon: Icon(Iconsax.more, color: AppColors.textMain, size: 22.sp),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                          onSelected: (value) => widget.onAction(value, widget.project),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'view_interests',
                              child: Row(
                                children: [
                                  Icon(Iconsax.people, color: AppColors.info, size: 18.sp),
                                  SizedBox(width: 10.w),
                                  Text('View Interests (${interests.length})', style: TextStyle(fontSize: 14.sp)),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Iconsax.trash, color: AppColors.error, size: 18.sp),
                                  SizedBox(width: 10.w),
                                  Text('Delete Project', style: TextStyle(fontSize: 14.sp, color: AppColors.error)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      title,
                      style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w900, color: AppColors.textMain),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (description.isNotEmpty) ...[
                      SizedBox(height: 10.h),
                      Text(
                        description,
                        style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary, height: 1.5),
                        maxLines: _isExpanded ? null : 2,
                        overflow: _isExpanded ? null : TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              
              // Details Section
              Container(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _buildInfoChip(Iconsax.people, '$maxMembers members', AppColors.info),
                        SizedBox(width: 10.w),
                        _buildInfoChip(Iconsax.heart, '${interests.length} interested', AppColors.pink),
                      ],
                    ),
                    if (techStack.isNotEmpty) ...[
                      SizedBox(height: 14.h),
                      Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: AppColors.purple.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppColors.purple.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          children: [
                            Icon(Iconsax.code, color: AppColors.purple, size: 18.sp),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                techStack,
                                style: TextStyle(fontSize: 13.sp, color: AppColors.textMain, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: 14.h),
                    InkWell(
                      onTap: () => setState(() => _isExpanded = !_isExpanded),
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 14.w),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isExpanded ? 'Show Less' : 'Show More',
                              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                            SizedBox(width: 6.w),
                            Icon(
                              _isExpanded ? Iconsax.arrow_up_2 : Iconsax.arrow_down_1,
                              color: AppColors.primary,
                              size: 16.sp,
                            ),
                          ],
                        ),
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

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16.sp),
          SizedBox(width: 6.w),
          Text(label, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
