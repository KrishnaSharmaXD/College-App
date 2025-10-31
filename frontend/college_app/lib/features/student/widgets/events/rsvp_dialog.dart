import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';
import '../../providers/student_providers.dart';

Future<void> showRSVPDialog(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> event,
  VoidCallback onSuccess,
) async {
  String? selectedStatus;
  final TextEditingController notesController = TextEditingController();

  await showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 40.h), // ✅ Add vertical padding
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 420.w,
            maxHeight: MediaQuery.of(context).size.height * 0.85, // ✅ Max 85% of screen height
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.2),
                blurRadius: 30.r,
                offset: Offset(0, 15.h),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // ✅ Important
            children: [
              // Header - Compact
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h), // ✅ Reduced padding
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF6366F1), Color(0xFF3B82F6)],
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20.r),
                    topRight: Radius.circular(20.r),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(Iconsax.calendar_add, color: Colors.white, size: 20.sp),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'RSVP to Event',
                        style: TextStyle(
                          fontSize: 18.sp, // ✅ Reduced from 20
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: Icon(Icons.close, color: Colors.white, size: 20.sp),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ],
                ),
              ),
              // Scrollable Content
              Flexible( // ✅ Use Flexible instead of Expanded
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20.w), // ✅ Reduced from 24
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Event Info - Compact
                      Container(
                        padding: EdgeInsets.all(12.w), // ✅ Reduced padding
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event['title'] ?? event['event_title'] ?? 'Event',
                              style: TextStyle(
                                fontSize: 15.sp, // ✅ Reduced
                                fontWeight: FontWeight.bold,
                                color: AppColors.textMain,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (event['event_date'] != null || event['location'] != null) ...[
                              SizedBox(height: 8.h),
                              if (event['event_date'] != null)
                                Row(
                                  children: [
                                    Icon(Iconsax.clock, color: AppColors.textSecondary, size: 14.sp),
                                    SizedBox(width: 6.w),
                                    Expanded(
                                      child: Text(
                                        event['event_date'],
                                        style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h), // ✅ Reduced
                      // RSVP Options
                      Text(
                        'Will you attend?',
                        style: TextStyle(
                          fontSize: 14.sp, // ✅ Reduced
                          fontWeight: FontWeight.bold,
                          color: AppColors.textMain,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      // Compact Options
                      _buildCompactRSVPOption(
                        value: 'attending',
                        groupValue: selectedStatus,
                        onChanged: (value) => setState(() => selectedStatus = value),
                        icon: Iconsax.tick_circle,
                        title: 'Yes, I\'ll attend!',
                        color: AppColors.success,
                      ),
                      SizedBox(height: 8.h),
                      _buildCompactRSVPOption(
                        value: 'maybe',
                        groupValue: selectedStatus,
                        onChanged: (value) => setState(() => selectedStatus = value),
                        icon: Iconsax.reserve,
                        title: 'Maybe, not sure',
                        color: AppColors.warning,
                      ),
                      SizedBox(height: 8.h),
                      _buildCompactRSVPOption(
                        value: 'not_attending',
                        groupValue: selectedStatus,
                        onChanged: (value) => setState(() => selectedStatus = value),
                        icon: Iconsax.close_circle,
                        title: 'Can\'t make it',
                        color: AppColors.error,
                      ),
                      SizedBox(height: 16.h),
                      // Optional Notes - Compact
                      Text(
                        'Notes (optional)',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMain,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      TextField(
                        controller: notesController,
                        maxLines: 2, // ✅ Reduced from 3
                        style: TextStyle(fontSize: 13.sp),
                        decoration: InputDecoration(
                          hintText: 'Any comments?',
                          hintStyle: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r),
                            borderSide: BorderSide(color: AppColors.primary, width: 2),
                          ),
                          contentPadding: EdgeInsets.all(12.w), // ✅ Reduced
                          isDense: true, // ✅ Added
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Footer - Compact
              Container(
                padding: EdgeInsets.all(16.w), // ✅ Reduced
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20.r),
                    bottomRight: Radius.circular(20.r),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h), // ✅ Reduced
                          side: BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                        ),
                        child: Text('Cancel', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: selectedStatus == null
                            ? null
                            : () async {
                                Navigator.of(dialogContext).pop();
                                final eventId = event['id'];
                                if (eventId == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Invalid event'),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }

                                final success = await ref.read(studentControllerProvider.notifier).rsvpToEvent(
                                      eventId: eventId,
                                      status: selectedStatus!,
                                      notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                                    );

                                if (context.mounted) {
                                  if (success) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: [
                                            Icon(Iconsax.tick_circle, color: Colors.white, size: 18.sp),
                                            SizedBox(width: 10.w),
                                            Expanded(
                                              child: Text(_getRSVPSuccessMessage(selectedStatus!)),
                                            ),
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
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                          elevation: 0,
                          disabledBackgroundColor: AppColors.border,
                        ),
                        child: Text('Submit', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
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
  );
}

// ✅ Compact RSVP option (no subtitle to save space)
Widget _buildCompactRSVPOption({
  required String value,
  required String? groupValue,
  required ValueChanged<String?> onChanged,
  required IconData icon,
  required String title,
  required Color color,
}) {
  final isSelected = value == groupValue;
  return InkWell(
    onTap: () => onChanged(value),
    borderRadius: BorderRadius.circular(10.r),
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h), // ✅ Compact padding
      decoration: BoxDecoration(
        color: isSelected ? color.withValues(alpha: 0.1) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isSelected ? color : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: isSelected ? color : AppColors.textSecondary, size: 20.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: isSelected ? color : AppColors.textMain,
              ),
            ),
          ),
          if (isSelected)
            Icon(Iconsax.tick_circle5, color: color, size: 20.sp),
        ],
      ),
    ),
  );
}

String _getRSVPSuccessMessage(String status) {
  switch (status) {
    case 'attending':
      return 'You\'re registered! See you there!';
    case 'maybe':
      return 'Marked as interested!';
    case 'not_attending':
      return 'RSVP updated';
    default:
      return 'RSVP submitted!';
  }
}
