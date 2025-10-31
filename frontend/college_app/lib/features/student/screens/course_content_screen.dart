import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../providers/student_providers.dart';
import '../controllers/student_controller.dart';
import 'topic_notes_screen.dart';
import '../widgets/course_unit_header.dart';
import '../widgets/course_topic_card.dart';
import '../widgets/course_loading_state.dart';
import '../widgets/course_error_state.dart';
import '../widgets/course_empty_state.dart';

class CourseContentScreen extends ConsumerStatefulWidget {
  final int courseId;
  final String courseTitle;
  
  const CourseContentScreen({
    Key? key,
    required this.courseId,
    required this.courseTitle,
  }) : super(key: key);

  @override
  ConsumerState<CourseContentScreen> createState() => _CourseContentScreenState();
}

class _CourseContentScreenState extends ConsumerState<CourseContentScreen> {
  Map<String, dynamic>? notesData;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    
    try {
      final notes = await ref.read(studentControllerProvider.notifier).getCourseNotes(widget.courseId);
      if (mounted) {
        setState(() {
          notesData = notes;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString();
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.courseTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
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
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const CourseLoadingState();
    }
    
    if (errorMessage != null) {
      return CourseErrorState(error: errorMessage!, onRetry: _loadNotes);
    }
    
    if (notesData == null || notesData!['notes'] == null) {
      return CourseEmptyState(onRefresh: _loadNotes);
    }
    
    return _buildNotesList();
  }

  Widget _buildNotesList() {
    final notes = notesData!['notes'] as Map<String, dynamic>;
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final unitTitle = notes.keys.elementAt(index);
        final topics = notes[unitTitle] as List;
        return Column(
          children: [
            CourseUnitHeader(unitTitle: unitTitle, topicsCount: topics.length),
            const SizedBox(height: 12),
            ...topics.map((topic) {
              return CourseTopicCard(
                unitTitle: unitTitle,
                topicTitle: topic['topic_title'],
                notes: topic['notes'],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TopicNotesScreen(
                        topicTitle: topic['topic_title'],
                        notes: topic['notes'],
                        unitTitle: unitTitle,
                      ),
                    ),
                  );
                },
              );
            }).toList(),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}
