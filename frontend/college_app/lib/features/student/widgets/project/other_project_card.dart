import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';

class OtherProjectCard extends StatefulWidget {
  final Map<String, dynamic> project;
  final VoidCallback onShowInterest;
  
  const OtherProjectCard({
    super.key,
    required this.project,
    required this.onShowInterest,
  });

  @override
  State<OtherProjectCard> createState() => _OtherProjectCardState();
}

class _OtherProjectCardState extends State<OtherProjectCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final title = widget.project['title'] ?? 'Untitled Project';
    final description = widget.project['description'] ?? '';
    final techStack = widget.project['tech_stack'] ?? '';
    final maxMembers = widget.project['max_members'] ?? 0;
    final creatorName = widget.project['creator_name'] ?? 'Unknown';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.purple.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.08),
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
                    colors: [AppColors.purple.withValues(alpha: 0.08), AppColors.pink.withValues(alpha: 0.05)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20.r,
                          backgroundColor: AppColors.purple.withValues(alpha: 0.2),
                          child: Text(
                            creatorName[0].toUpperCase(),
                            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.purple),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(creatorName, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.textMain)),
                              Text('Project Creator', style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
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
              
              // Details
              Container(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  children: [
                    if (techStack.isNotEmpty) ...[
                      Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: AppColors.indigo.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppColors.indigo.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          children: [
                            Icon(Iconsax.code, color: AppColors.indigo, size: 18.sp),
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
                      SizedBox(height: 14.h),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoChip(Iconsax.people, '$maxMembers max', AppColors.info),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _isExpanded = !_isExpanded),
                            borderRadius: BorderRadius.circular(10.r),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 10.h),
                              decoration: BoxDecoration(
                                color: AppColors.textSecondary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _isExpanded ? 'Less' : 'More',
                                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.textMain),
                                  ),
                                  SizedBox(width: 4.w),
                                  Icon(_isExpanded ? Iconsax.arrow_up_2 : Iconsax.arrow_down_1, size: 14.sp),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    // Interest Button
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFFEC4899), Color(0xFFF43F5E)]),
                        borderRadius: BorderRadius.circular(14.r),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEC4899).withValues(alpha: 0.3),
                            blurRadius: 10.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: widget.onShowInterest,
                          borderRadius: BorderRadius.circular(14.r),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Iconsax.heart5, color: Colors.white, size: 18.sp),
                                SizedBox(width: 10.w),
                                Text('Show Interest', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                              ],
                            ),
                          ),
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
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 16.sp),
          SizedBox(width: 6.w),
          Text(label, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
