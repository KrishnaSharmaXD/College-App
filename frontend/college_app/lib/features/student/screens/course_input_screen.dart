import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/colors.dart';
import '../providers/student_providers.dart';
import '../controllers/student_controller.dart';
import 'curriculum_display_screen.dart';
import '../widgets/course/course_header_card.dart';
import '../widgets/course/course_input_field.dart';
import '../widgets/course/course_generate_button.dart';
import '../widgets/course/suggested_prompts_grid.dart';
import '../widgets/course/refinement_dialog.dart';

class CourseInputScreen extends ConsumerStatefulWidget {
  const CourseInputScreen({Key? key}) : super(key: key);
  
  @override
  ConsumerState<CourseInputScreen> createState() => _CourseInputScreenState();
}

class _CourseInputScreenState extends ConsumerState<CourseInputScreen> {
  final TextEditingController _queryController = TextEditingController();

  final List<String> suggestedPrompts = [
    "I want to master Android development with Kotlin",
    "I want to learn web development from scratch",
    "I want to become a data scientist",
    "I want to learn machine learning and AI",
    "I want to master React Native development",
    "I want to learn Python programming for beginners",
    "I want to become a full-stack developer",
    "I want to learn iOS development with Swift"
  ];

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGenerating = ref.watch(courseGeneratingProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Generate AI Course', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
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
            colors: [AppColors.indigo.withOpacity(0.15), AppColors.purple.withOpacity(0.15)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CourseHeaderCard(),
                const SizedBox(height: 32),
                CourseInputField(
                  controller: _queryController,
                  isGenerating: isGenerating,
                ),
                const SizedBox(height: 24),
                CourseGenerateButton(
                  isGenerating: isGenerating,
                  onPressed: _generateCourse,
                ),
                const SizedBox(height: 32),
                SuggestedPromptsGrid(
                  prompts: suggestedPrompts,
                  onPromptSelected: _selectPrompt,
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectPrompt(String prompt) {
    setState(() {
      _queryController.text = prompt;
    });
  }

  Future<void> _generateCourse() async {
    final query = _queryController.text.trim();
    
    if (query.isEmpty) {
      _showError('Please enter what you want to learn');
      return;
    }
    
    if (query.length < 5) {
      _showError('Please be more specific about what you want to learn');
      return;
    }

    try {
      final success = await ref.read(studentControllerProvider.notifier).generateCoursePhase1(query);
      
      if (success && mounted) {
        final curriculum = ref.read(generatedCurriculumProvider);
        
        if (curriculum != null) {
          final wasRefined = curriculum['was_refined'] ?? false;
          final originalQuery = curriculum['original_query'] ?? query;
          final refinedQuery = curriculum['refined_query'] ?? query;

          if (wasRefined) {
            await showRefinementDialog(
              context: context,
              originalQuery: originalQuery,
              refinedQuery: refinedQuery,
            );
          }

          final curriculumWithQuery = Map<String, dynamic>.from(curriculum);
          curriculumWithQuery['original_query'] = originalQuery;
          curriculumWithQuery['refined_query'] = refinedQuery;

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => CurriculumDisplayScreen(
                  curriculum: curriculumWithQuery,
                  isPreview: true,
                ),
              ),
            );
          }
        } else {
          _showError('No curriculum generated');
        }
      }
    } catch (e) {
      _showError('Failed to generate course: ${e.toString()}');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}
