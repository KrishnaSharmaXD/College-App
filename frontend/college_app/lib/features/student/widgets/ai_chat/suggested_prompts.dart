import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/theme/colors.dart';

class SuggestedPrompts extends StatelessWidget {
  final Function(String) onPromptTap;

  const SuggestedPrompts({super.key, required this.onPromptTap});

  final List<Map<String, dynamic>> prompts = const [
    {
      'text': 'What is my attendance?',
      'icon': Iconsax.user,
      'gradient': [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    },
    {
      'text': 'Help with calculus',
      'icon': Iconsax.math,
      'gradient': [Color(0xFF10B981), Color(0xFF14B8A6)],
    },
    {
      'text': 'Essay writing tips',
      'icon': Iconsax.document_text,
      'gradient': [Color(0xFFF59E0B), Color(0xFFF97316)],
    },
    {
      'text': 'Study schedule',
      'icon': Iconsax.calendar,
      'gradient': [Color(0xFFEC4899), Color(0xFFF43F5E)],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Text(
            'Try asking:',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        SizedBox(height: 16.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: prompts.map((prompt) => _buildPromptChip(prompt)).toList(),
        ),
      ],
    );
  }

  Widget _buildPromptChip(Map<String, dynamic> prompt) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: (prompt['gradient'] as List<Color>),
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: (prompt['gradient'] as List<Color>)[0].withValues(alpha: 0.3),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onPromptTap(prompt['text']),
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  prompt['icon'] as IconData,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  prompt['text'],
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
