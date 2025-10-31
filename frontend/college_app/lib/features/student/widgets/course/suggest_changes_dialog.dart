import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';
import '../../controllers/student_controller.dart';
import '../../providers/student_providers.dart';
import '../../screens/curriculum_display_screen.dart';

Future<void> showSuggestChangesDialog(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> curriculum,
) async {
  final TextEditingController controller = TextEditingController();
  
  await showDialog(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: AppColors.indigo.withValues(alpha: 0.2), blurRadius: 30, offset: const Offset(0, 15)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white.withValues(alpha: 0.95), Colors.white.withValues(alpha: 0.85)],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.indigo.withValues(alpha: 0.15), AppColors.purple.withValues(alpha: 0.15)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Iconsax.edit_2, color: AppColors.indigo, size: 28),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Suggest Changes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tell our AI how you\'d like to modify this curriculum',
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.indigo.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.indigo.withValues(alpha: 0.2)),
                    ),
                    child: TextField(
                      controller: controller,
                      maxLines: 4,
                      style: const TextStyle(fontSize: 14, color: AppColors.textMain),
                      decoration: InputDecoration(
                        hintText: 'Example: Add more focus on advanced topics, reduce the duration to 8 weeks',
                        hintStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary.withValues(alpha: 0.6)),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Cancel', style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final changes = controller.text.trim();
                            Navigator.of(dialogContext).pop();
                            if (changes.isNotEmpty) {
                              _handleSuggestChanges(context, ref, curriculum, changes);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.indigo,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _handleSuggestChanges(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> curriculum,
  String changes,
) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(color: AppColors.indigo),
              SizedBox(height: 16),
              Text('Regenerating curriculum...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textMain)),
            ],
          ),
        ),
      ),
    ),
  );

  try {
    final refinedQuery = curriculum['refined_query'] ?? curriculum['original_query'] ?? '';
    final success = await ref.read(studentControllerProvider.notifier).regenerateCurriculumPhase2(refinedQuery, changes);
    
    if (context.mounted) Navigator.pop(context);

    if (success == true && context.mounted) {
      final updatedCurriculum = ref.read(generatedCurriculumProvider);
      if (updatedCurriculum != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (ctx) => CurriculumDisplayScreen(curriculum: updatedCurriculum, isPreview: true),
          ),
        );
      }
    }
  } catch (e) {
    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: AppColors.error),
      );
    }
  }
}
