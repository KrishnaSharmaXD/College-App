import 'dart:ui'; // For ImageFilter
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/course_model.dart';
import '../services/admin_controller.dart';
import '../services/admin_providers.dart';
import '../../../shared/widgets/glowing_text_field.dart';
import '../../../shared/widgets/animated_gradient_button.dart';

class CourseInputCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  const CourseInputCard({
    super.key,
    required this.child,
    this.borderRadius = 28,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.surface.withOpacity(0.32),
                Theme.of(context).colorScheme.primary.withOpacity(0.11),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.14),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.13),
                blurRadius: 20,
                offset: Offset(0, 16),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class CreateCourseScreen extends ConsumerStatefulWidget {
  const CreateCourseScreen({Key? key}) : super(key: key);

  @override
  ConsumerState createState() => _CreateCourseScreenState();
}

class _CreateCourseScreenState extends ConsumerState<CreateCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _descController = TextEditingController();
  final _semController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _descController.dispose();
    _semController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(adminControllerProvider.notifier);

    final course = Course(
      id: 0,
      name: _nameController.text.trim(),
      code: _codeController.text.trim().toUpperCase(),
      description: _descController.text.trim(),
      numberOfSemesters: int.parse(_semController.text.trim()),
    );

    final result = await notifier.createCourse(course);

    if (result) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('🎉 Course created!')));
        Navigator.of(context).pop(true);
      }
    } else {
      final error =
          ref.read(adminControllerProvider).errorMessage ?? 'Unknown error';
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminControllerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Create New Course'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff2b5876), Color(0xff4e4376)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
            child: CourseInputCard(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
                child: Form(
                  key: _formKey,
                  child: AbsorbPointer(
                    absorbing:
                        adminState.status == AdminActionStatus.loading,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          "Course Details",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 197, 207, 45),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 28),
                        GlowingTextField(
                          label: 'Course Name *',
                          hintText: 'Enter course name',
                          prefixIcon: Icons.library_books,
                          controller: _nameController,
                          validator: (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                        const SizedBox(height: 20),
                        GlowingTextField(
                          label: 'Course Code * (unique)',
                          hintText: 'E.g. IT101',
                          prefixIcon: Icons.code,
                          controller: _codeController,
                          validator: (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                        const SizedBox(height: 20),
                        GlowingTextField(
                          label: 'Description',
                          hintText: 'Description (optional)',
                          prefixIcon: Icons.text_fields,
                          controller: _descController,
                        ),
                        const SizedBox(height: 20),
                        GlowingTextField(
                          label: 'Number of Semesters *',
                          hintText: 'e.g. 8',
                          prefixIcon: Icons.confirmation_number,
                          controller: _semController,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty)
                              return 'Required';
                            final val = int.tryParse(v.trim());
                            if (val == null || val < 1)
                              return 'Enter a valid positive integer';
                            return null;
                          },
                        ),
                        const SizedBox(height: 36),
                        AnimatedGradientButton(
                          text: adminState.status ==
                                  AdminActionStatus.loading
                              ? 'Creating...'
                              : 'Create Course',
                          loading: adminState.status ==
                              AdminActionStatus.loading,
                          icon: Icons.check_circle_outline_rounded,
                          onTap: adminState.status ==
                                  AdminActionStatus.loading
                              ? null
                              : _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
