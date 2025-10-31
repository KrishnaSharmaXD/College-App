import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/colors.dart';
import '../providers/student_providers.dart';
import '../controllers/student_controller.dart';
import 'unit_detail_screen.dart';
import 'ai_course_generator_screen.dart';
import '../widgets/course/curriculum_header_card.dart';
import '../widgets/course/curriculum_unit_card.dart';
import '../widgets/course/curriculum_action_buttons.dart';
import '../widgets/course/exit_confirmation_dialog.dart';
import '../widgets/course/suggest_changes_dialog.dart';

class CurriculumDisplayScreen extends ConsumerWidget {
  final Map<String, dynamic> curriculum;
  final bool isPreview;

  const CurriculumDisplayScreen({
    Key? key,
    required this.curriculum,
    this.isPreview = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final units = List<Map<String, dynamic>>.from(curriculum['units'] ?? []);

    return WillPopScope(
      onWillPop: () async {
        if (isPreview) {
          final shouldPop = await showExitConfirmationDialog(context);
          return shouldPop ?? false;
        }
        return true;
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text(
            isPreview ? 'Course Preview' : 'Course Details',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Iconsax.arrow_left, color: Colors.white),
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.indigo.withOpacity(0.1), AppColors.purple.withOpacity(0.1)],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isPreview) _buildPreviewBanner(),
                  const SizedBox(height: 16),
                  CurriculumHeaderCard(curriculum: curriculum),
                  const SizedBox(height: 32),
                  const Text('Course Units', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textMain)),
                  const SizedBox(height: 4),
                  const Text('Tap on any unit to see detailed topics', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 20),
                  ...units.asMap().entries.map((entry) {
                    return CurriculumUnitCard(
                      unit: entry.value,
                      unitNumber: entry.key + 1,
                      colorIndex: entry.key,
                      onTap: () => _openUnitDetails(context, entry.value, entry.key + 1),
                    );
                  }).toList(),
                  const SizedBox(height: 32),
                  if (isPreview)
                    CurriculumActionButtons(
                      onSuggestChanges: () => showSuggestChangesDialog(context, ref, curriculum),
                      onAccept: () => _acceptCurriculum(context, ref),
                    ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        children: const [
          Icon(Iconsax.info_circle, color: AppColors.warning, size: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Preview Mode: Accept to save this course',
              style: TextStyle(color: AppColors.warning, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _openUnitDetails(BuildContext context, Map<String, dynamic> unit, int unitNumber) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UnitDetailScreen(unit: unit, unitNumber: unitNumber),
      ),
    );
  }

  Future<void> _acceptCurriculum(BuildContext context, WidgetRef ref) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => WillPopScope(
        onWillPop: () async => false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                CircularProgressIndicator(color: AppColors.indigo),
                SizedBox(height: 16),
                Text('Saving Course...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textMain)),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final courseId = await ref.read(studentControllerProvider.notifier).saveAcceptedCourse(curriculum);
      if (context.mounted) Navigator.pop(context);
      
      if (courseId != null && context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (ctx) => const AICourseGeneratorScreen()),
          (route) => false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Iconsax.tick_circle, color: Colors.white, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('✅ Course Saved Successfully!', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                      SizedBox(height: 4),
                      Text('AI notes generating in background (1-2 min).\nPull to refresh when ready!', style: TextStyle(fontSize: 12, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 5),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: AppColors.error, duration: const Duration(seconds: 4)),
        );
      }
    }
  }
}
