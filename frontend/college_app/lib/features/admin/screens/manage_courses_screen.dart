import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import 'create_course_screen.dart';
import '../services/admin_controller.dart';
import '../services/admin_providers.dart';
import '../widgets/course_list_item.dart';
import '../widgets/empty_courses_state.dart';
import '../widgets/gradient_fab.dart';

class ManageCoursesScreen extends ConsumerStatefulWidget {
  const ManageCoursesScreen({Key? key}) : super(key: key);
  @override
  ConsumerState createState() => _ManageCoursesScreenState();
}

class _ManageCoursesScreenState extends ConsumerState<ManageCoursesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(adminControllerProvider.notifier).getAllCourses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminControllerProvider);
    final courses = adminState.courses ?? [];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Manage Courses',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.indigo, fontSize: 20),
        ),
        backgroundColor: Colors.white.withOpacity(0.9),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Iconsax.arrow_left, color: AppColors.indigo),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppColors.indigo.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Iconsax.refresh, color: AppColors.indigo, size: 20),
              onPressed: () {
                ref.read(adminControllerProvider.notifier).getAllCourses();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: GradientFAB(
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateCourseScreen()),
          );
          if (created == true) {
            ref.read(adminControllerProvider.notifier).getAllCourses();
          }
        },
        icon: Iconsax.add,
        tooltip: 'Add Course',
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xfff5f7fa), Color(0xffc3cfe2)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Builder(
            builder: (context) {
              if (adminState.status == AdminActionStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (adminState.errorMessage != null && adminState.errorMessage!.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Iconsax.warning_2, color: AppColors.error, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          adminState.errorMessage!,
                          style: const TextStyle(color: AppColors.error, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (courses.isEmpty) {
                return const EmptyCoursesState();
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemBuilder: (context, idx) {
                  final course = courses[idx];
                  return CourseListItem(
                    course: course,
                    index: idx,
                  );
                },
                separatorBuilder: (context, idx) => const SizedBox(height: 12),
                itemCount: courses.length,
              );
            },
          ),
        ),
      ),
    );
  }
}
