import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';
import '../../providers/student_providers.dart';

Future<void> showCreateProjectDialog(
  BuildContext context,
  WidgetRef ref,
  VoidCallback onSuccess,
) async {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final techStackController = TextEditingController();
  final maxMembersController = TextEditingController(text: '5');

  await showDialog(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        constraints: BoxConstraints(maxWidth: 500.w, maxHeight: 700.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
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
                // Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(24.w),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF6366F1), Color(0xFF10B981)],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(Iconsax.add_square, color: Colors.white, size: 24.sp),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Text(
                          'Create New Project',
                          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: Icon(Icons.close, color: Colors.white, size: 24.sp),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Project Title'),
                        SizedBox(height: 8.h),
                        _buildTextField(
                          controller: titleController,
                          hint: 'e.g., AI Study Buddy App',
                          icon: Iconsax.document_text,
                        ),
                        SizedBox(height: 20.h),
                        
                        _buildLabel('Description'),
                        SizedBox(height: 8.h),
                        _buildTextField(
                          controller: descriptionController,
                          hint: 'Describe your project idea...',
                          icon: Iconsax.note_text,
                          maxLines: 4,
                        ),
                        SizedBox(height: 20.h),
                        
                        _buildLabel('Tech Stack (comma separated)'),
                        SizedBox(height: 8.h),
                        _buildTextField(
                          controller: techStackController,
                          hint: 'e.g., Flutter, Firebase, Python',
                          icon: Iconsax.code,
                        ),
                        SizedBox(height: 20.h),
                        
                        _buildLabel('Max Team Members'),
                        SizedBox(height: 8.h),
                        _buildTextField(
                          controller: maxMembersController,
                          hint: '5',
                          icon: Iconsax.people,
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Footer
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Colors.grey.shade200)),
                  ),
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
                            if (titleController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: const Text('Please enter a project title'), backgroundColor: AppColors.error),
                              );
                              return;
                            }
                            
                            Navigator.of(dialogContext).pop();
                            
                            // ✅ FIXED: Correct method signature
                            final success = await ref.read(studentControllerProvider.notifier).createProject(
                              title: titleController.text.trim(),
                              description: descriptionController.text.trim(),
                              technologies: techStackController.text.trim().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                              lookingFor: ['Collaborators'],
                              duration: '3-6 months',
                              experienceLevel: 'Beginner',
                            );
                            
                            if (context.mounted) {
                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        Icon(Iconsax.tick_circle, color: Colors.white, size: 20.sp),
                                        SizedBox(width: 10.w),
                                        const Text('Project created successfully!'),
                                      ],
                                    ),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                                onSuccess();
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                            elevation: 0,
                          ),
                          child: Text('Create Project', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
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

Widget _buildLabel(String text) {
  return Text(
    text,
    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.textMain),
  );
}

Widget _buildTextField({
  required TextEditingController controller,
  required String hint,
  required IconData icon,
  int maxLines = 1,
  TextInputType? keyboardType,
}) {
  return Container(
    decoration: BoxDecoration(
      color: AppColors.primary.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
    ),
    child: TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: TextStyle(fontSize: 14.sp, color: AppColors.textMain),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary.withValues(alpha: 0.6)),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20.sp),
        border: InputBorder.none,
        contentPadding: EdgeInsets.all(16.w),
      ),
    ),
  );
}
