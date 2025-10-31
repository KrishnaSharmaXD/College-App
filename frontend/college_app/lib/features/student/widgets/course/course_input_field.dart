import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';

class CourseInputField extends StatelessWidget {
  final TextEditingController controller;
  final bool isGenerating;

  const CourseInputField({
    super.key,
    required this.controller,
    required this.isGenerating,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'What do you want to learn?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.indigo.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(color: AppColors.indigo.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white.withOpacity(0.95), Colors.white.withOpacity(0.85)],
                  ),
                ),
                child: TextField(
                  controller: controller,
                  enabled: !isGenerating,
                  maxLines: 5,
                  style: const TextStyle(fontSize: 16, color: AppColors.textMain),
                  decoration: InputDecoration(
                    hintText: 'Example: I want to master Flutter development and build production-ready apps',
                    hintStyle: TextStyle(fontSize: 14, color: AppColors.textSecondary.withOpacity(0.6)),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 16, right: 12, top: 12),
                      child: Icon(Iconsax.edit, color: AppColors.indigo, size: 24),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
