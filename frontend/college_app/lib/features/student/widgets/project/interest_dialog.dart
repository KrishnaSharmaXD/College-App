import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';
import '../../providers/student_providers.dart';

Future<void> showInterestDialog(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> project,
) async {
  final messageController = TextEditingController();

  await showDialog(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        constraints: BoxConstraints(maxWidth: 450.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(color: AppColors.pink.withValues(alpha: 0.2), blurRadius: 30.r, offset: Offset(0, 15.h)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(24.w),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFEC4899), Color(0xFFF43F5E)]),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(12.r)),
                        child: Icon(Iconsax.heart5, color: Colors.white, size: 24.sp),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Text('Show Interest', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w900, color: Colors.white)),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: Icon(Icons.close, color: Colors.white, size: 24.sp),
                        style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.2)),
                      ),
                    ],
                  ),
                ),
                
                // Content
                Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: AppColors.pink.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppColors.pink.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          children: [
                            Icon(Iconsax.code, color: AppColors.pink, size: 20.sp),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                project['title'] ?? 'Untitled Project',
                                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.textMain),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Text('Why are you interested?', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.textMain)),
                      SizedBox(height: 10.h),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.pink.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppColors.pink.withValues(alpha: 0.15)),
                        ),
                        child: TextField(
                          controller: messageController,
                          maxLines: 4,
                          style: TextStyle(fontSize: 14.sp, color: AppColors.textMain),
                          decoration: InputDecoration(
                            hintText: 'Tell the creator why you\'d be a great fit for their team...',
                            hintStyle: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary.withValues(alpha: 0.6)),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(16.w),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Footer
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.shade200))),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            side: BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                          ),
                          child: Text('Cancel', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () async {
                            final message = messageController.text.trim();
                            if (message.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: const Text('Please write a message'), backgroundColor: AppColors.error),
                              );
                              return;
                            }
                            
                            Navigator.of(dialogContext).pop();
                            
                            // ✅ FIXED: Correct method name and signature
                            final projectId = project['id'];
                            if (projectId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: const Text('Invalid project'), backgroundColor: AppColors.error),
                              );
                              return;
                            }
                            
                            final success = await ref.read(studentControllerProvider.notifier).showInterest(
                              projectId: projectId,
                              message: message,
                            );
                            
                            if (context.mounted) {
                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        Icon(Iconsax.heart5, color: Colors.white, size: 20.sp),
                                        SizedBox(width: 10.w),
                                        const Text('Interest sent successfully!'),
                                      ],
                                    ),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.pink,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                            elevation: 0,
                          ),
                          child: Text('Send Interest', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
