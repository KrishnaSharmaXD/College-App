import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../../features/auth/auth_providers.dart';
import '../../features/student/providers/student_providers.dart';
import '../../features/teacher/providers/teacher_providers.dart';

class UnifiedSubjectDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> subject;
  final Map<String, dynamic> classroom;
  final bool isTeacher;
  final bool isCreator;

  const UnifiedSubjectDetailScreen({
    Key? key,
    required this.subject,
    required this.classroom,
    required this.isTeacher,
    required this.isCreator,
  }) : super(key: key);

  @override
  ConsumerState<UnifiedSubjectDetailScreen> createState() =>
      _UnifiedSubjectDetailScreenState();
}

class _UnifiedSubjectDetailScreenState
    extends ConsumerState<UnifiedSubjectDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final tabCount = widget.isTeacher && !widget.isCreator ? 3 : 4;
    _tabController = TabController(length: tabCount, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!widget.isTeacher || widget.isCreator) {
        ref
            .read(studentControllerProvider.notifier)
            .selectSubject(widget.subject['id']);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.subject['name'] ?? 'Subject',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                fontSize: 18.sp,
              ),
            ),
            Text(
              widget.classroom['name'] ?? 'Classroom',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        leading: IconButton(
          onPressed: () {
            if (!widget.isTeacher) {
              ref.read(studentControllerProvider.notifier).clearSelectedSubject();
            }
            Navigator.pop(context);
          },
          icon: Icon(
            Iconsax.arrow_left,
            color: AppColors.primary,
          ),
        ),
        actions: widget.isCreator
            ? [
                PopupMenuButton(
                  onSelected: _handleSubjectAction,
                  icon: Icon(Iconsax.more, color: AppColors.primary),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'add_content',
                      child: Row(
                        children: [
                          Icon(Iconsax.add, size: 16.sp),
                          SizedBox(width: 8.w),
                          const Text('Add Content'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'manage',
                      child: Row(
                        children: [
                          Icon(Iconsax.setting_2, size: 16.sp),
                          SizedBox(width: 8.w),
                          const Text('Manage Subject'),
                        ],
                      ),
                    ),
                  ],
                ),
              ]
            : null,
        bottom: TabBar(
          controller: _tabController,
          tabs: _buildTabs(),
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          labelStyle: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _buildTabViews(),
      ),
    );
  }

  List<Tab> _buildTabs() {
    final tabs = [
      Tab(
        icon: Icon(Iconsax.document_text, size: 18.sp),
        text: 'Notes',
      ),
      Tab(
        icon: Icon(Iconsax.task_square, size: 18.sp),
        text: 'Assignments',
      ),
      Tab(
        icon: Icon(Iconsax.calendar_1, size: 18.sp),
        text: 'Schedule',
      ),
    ];

    if (!widget.isTeacher || widget.isCreator) {
      tabs.insert(
        2,
        Tab(
          icon: Icon(Iconsax.message, size: 18.sp),
          text: 'Doubt Chat',
        ),
      );
    }

    return tabs;
  }

  List<Widget> _buildTabViews() {
    final views = [
      _buildNotesTab(),
      _buildAssignmentsTab(),
      _buildScheduleTab(),
    ];

    if (!widget.isTeacher || widget.isCreator) {
      views.insert(2, _buildDoubtChatTab());
    }

    return views;
  }

  Widget _buildNotesTab() {
    final notes = ref.watch(subjectNotesProvider) ?? [];
    return RefreshIndicator(
      onRefresh: () async {
        await ref
            .read(studentControllerProvider.notifier)
            .loadSubjectContent(widget.subject['id']);
      },
      color: AppColors.primary,
      child: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: notes.length + (widget.isCreator ? 1 : 0),
        itemBuilder: (context, index) {
          if (widget.isCreator && index == 0) {
            return _buildAddContentCard('note');
          }

          final noteIndex = widget.isCreator ? index - 1 : index;
          if (noteIndex >= 0 && noteIndex < notes.length) {
            final note = notes[noteIndex];
            return _buildNoteCard(note);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildAddContentCard(String contentType) {
    final isNote = contentType == 'note';
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showAddContentDialog(contentType),
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                  child: Icon(
                    isNote ? Iconsax.add : Iconsax.task_square,
                    color: AppColors.primary,
                    size: 32.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  isNote ? 'Add New Note' : 'Create Assignment',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  isNote
                      ? 'Share study materials and announcements'
                      : 'Create assignments for students',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoteCard(Map<String, dynamic> note) {
    final isAnnouncement = note['content_type'] == 'announcement';
    final color = isAnnouncement ? AppColors.info : AppColors.success;
    final icon = isAnnouncement ? Iconsax.notification : Iconsax.document_text;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openNoteFullScreen(note),
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        icon,
                        color: color,
                        size: 18.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            note['title'] ?? 'Note',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMain,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            _formatDate(note['created_at']),
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        isAnnouncement ? 'ANNOUNCEMENT' : 'NOTE',
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (widget.isCreator) ...[
                      SizedBox(width: 8.w),
                      PopupMenuButton(
                        onSelected: (value) => _handleNoteAction(value, note),
                        icon: Icon(Iconsax.more, size: 16.sp),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Iconsax.edit, size: 14.sp),
                                SizedBox(width: 6.w),
                                const Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Iconsax.trash,
                                    size: 14.sp, color: AppColors.error),
                                SizedBox(width: 6.w),
                                Text('Delete',
                                    style: TextStyle(color: AppColors.error)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
                if (note['description'] != null &&
                    note['description'].toString().isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  Text(
                    note['description'],
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textMain,
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                SizedBox(height: 12.h),
                Row(
                  children: [
                    if (note['file_path'] != null) ...[
                      Icon(
                        Iconsax.document,
                        color: color,
                        size: 14.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'PDF Attached',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                    ] else
                      const Spacer(),
                    Text(
                      'Tap to read full content',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAssignmentsTab() {
    final assignments = ref.watch(subjectAssignmentsProvider) ?? [];
    return RefreshIndicator(
      onRefresh: () async {
        await ref
            .read(studentControllerProvider.notifier)
            .loadSubjectContent(widget.subject['id']);
      },
      color: AppColors.primary,
      child: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: assignments.length + (widget.isCreator ? 1 : 0),
        itemBuilder: (context, index) {
          if (widget.isCreator && index == 0) {
            return _buildAddContentCard('assignment');
          }

          final assignmentIndex = widget.isCreator ? index - 1 : index;
          if (assignmentIndex >= 0 && assignmentIndex < assignments.length) {
            final assignment = assignments[assignmentIndex];
            return _buildAssignmentCard(assignment);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildAssignmentCard(Map<String, dynamic> assignment) {
    final status = 'not_started';
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (status) {
      case 'submitted':
        statusColor = AppColors.info;
        statusIcon = Iconsax.tick_circle;
        statusText = 'SUBMITTED';
        break;
      case 'graded':
        statusColor = AppColors.success;
        statusIcon = Iconsax.award;
        statusText = 'GRADED';
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusIcon = Iconsax.clock;
        statusText = 'PENDING';
        break;
      default:
        statusColor = AppColors.error;
        statusIcon = Iconsax.warning_2;
        statusText = 'NOT STARTED';
    }

    int? daysLeft;
    bool isOverdue = false;
    if (assignment['due_date'] != null) {
      try {
        final dueDate = DateTime.parse(assignment['due_date']);
        final now = DateTime.now();
        daysLeft = dueDate.difference(now).inDays;
        isOverdue = daysLeft < 0;
      } catch (e) {
        // Handle date parsing error
      }
    }

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showAssignmentDetails(assignment),
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        statusIcon,
                        color: statusColor,
                        size: 18.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            assignment['title'] ?? 'Assignment',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMain,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Posted: ${_formatDate(assignment['created_at'])}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (widget.isCreator) ...[
                      SizedBox(width: 8.w),
                      PopupMenuButton(
                        onSelected: (value) =>
                            _handleAssignmentAction(value, assignment),
                        icon: Icon(Iconsax.more, size: 16.sp),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Iconsax.edit, size: 14.sp),
                                SizedBox(width: 6.w),
                                const Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'submissions',
                            child: Row(
                              children: [
                                Icon(Iconsax.document, size: 14.sp),
                                SizedBox(width: 6.w),
                                const Text('View Submissions'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Iconsax.trash,
                                    size: 14.sp, color: AppColors.error),
                                SizedBox(width: 6.w),
                                Text('Delete',
                                    style: TextStyle(color: AppColors.error)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
                if (assignment['description'] != null &&
                    assignment['description'].toString().isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  Text(
                    assignment['description'],
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textMain,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 12.h),
                ],
                if (assignment['due_date'] != null) ...[
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: isOverdue
                          ? AppColors.error.withValues(alpha: 0.08)
                          : statusColor.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: isOverdue
                            ? AppColors.error.withValues(alpha: 0.2)
                            : statusColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Iconsax.calendar_1,
                          color: isOverdue ? AppColors.error : statusColor,
                          size: 14.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Due: ${_formatDate(assignment['due_date'])}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: isOverdue ? AppColors.error : statusColor,
                          ),
                        ),
                        const Spacer(),
                        if (daysLeft != null) ...[
                          if (isOverdue) ...[
                            Text(
                              'OVERDUE',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.error,
                              ),
                            ),
                          ] else if (daysLeft <= 3) ...[
                            Text(
                              '$daysLeft days left',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ] else ...[
                            Text(
                              '$daysLeft days left',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
                if (!widget.isCreator &&
                    status != 'submitted' &&
                    status != 'graded') ...[
                  SizedBox(height: 12.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showSubmissionDialog(assignment),
                      icon: Icon(Iconsax.document_upload, size: 16.sp),
                      label: const Text('Upload Submission'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoubtChatTab() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(
                color: Colors.grey.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Iconsax.message,
                color: AppColors.primary,
                size: 20.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  widget.isCreator ? 'Student Doubts' : 'Ask Your Doubts',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMain,
                  ),
                ),
              ),
              Text(
                'Chat coming soon!',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.info,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Iconsax.message,
                  color: AppColors.textSecondary,
                  size: 64.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  'Doubt Chat',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMain,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Chat functionality will be available soon',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.calendar_1,
            color: AppColors.textSecondary,
            size: 64.sp,
          ),
          SizedBox(height: 16.h),
          Text(
            'Class Schedule',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textMain,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Subject schedule and timetable will appear here',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (widget.isCreator) ...[
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Schedule management coming soon!')),
                );
              },
              icon: Icon(Iconsax.add, size: 16.sp),
              label: const Text('Add Schedule'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Utility methods
  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'Unknown';
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'Today';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return 'Invalid date';
    }
  }

  // Action handlers
  void _handleSubjectAction(String action) {
    switch (action) {
      case 'add_content':
        _showContentTypeSelector();
        break;
      case 'manage':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Subject management coming soon!')),
        );
        break;
    }
  }

  void _showContentTypeSelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: const Text('Add Content'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Iconsax.document_text, color: AppColors.success),
              title: const Text('Add Note'),
              subtitle: const Text('Study materials and resources'),
              onTap: () {
                Navigator.pop(context);
                _showAddContentDialog('note');
              },
            ),
            ListTile(
              leading: Icon(Iconsax.task_square, color: AppColors.primary),
              title: const Text('Create Assignment'),
              subtitle: const Text('Homework and projects'),
              onTap: () {
                Navigator.pop(context);
                _showAddContentDialog('assignment');
              },
            ),
            ListTile(
              leading: Icon(Iconsax.notification, color: AppColors.info),
              title: const Text('Post Announcement'),
              subtitle: const Text('Important notices'),
              onTap: () {
                Navigator.pop(context);
                _showAddContentDialog('announcement');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddContentDialog(String contentType) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final dueDateController = TextEditingController();
    DateTime? selectedDueDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text('Add ${contentType.toUpperCase()}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Title *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                maxLines: 4,
              ),
              if (contentType == 'assignment') ...[
                SizedBox(height: 16.h),
                TextField(
                  controller: dueDateController,
                  decoration: InputDecoration(
                    labelText: 'Due Date',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    suffixIcon: const Icon(Iconsax.calendar_1),
                  ),
                  readOnly: true,
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() {
                        selectedDueDate = date;
                        dueDateController.text =
                            '${date.day}/${date.month}/${date.year}';
                      });
                    }
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isNotEmpty) {
                  Navigator.pop(context);
                  String? dueDate;
                  if (selectedDueDate != null) {
                    dueDate = selectedDueDate!.toIso8601String();
                  }

                  final success = await ref
                      .read(teacherControllerProvider.notifier)
                      .createContent(
                        subjectId: widget.subject['id'],
                        title: titleController.text.trim(),
                        description: descriptionController.text.trim().isEmpty
                            ? null
                            : descriptionController.text.trim(),
                        contentType: contentType,
                        dueDate: dueDate,
                      );

                  if (success) {
                    await ref
                        .read(studentControllerProvider.notifier)
                        .loadSubjectContent(widget.subject['id']);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              Icon(Iconsax.tick_circle,
                                  color: Colors.white, size: 18.sp),
                              SizedBox(width: 12.w),
                              Text(
                                  '${contentType.toUpperCase()} created successfully!'),
                            ],
                          ),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      );
                    }
                  } else {
                    final teacherState = ref.read(teacherControllerProvider);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed: ${teacherState.errorMessage}'),
                          backgroundColor: AppColors.error,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      );
                    }
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNoteAction(String action, Map<String, dynamic> note) {
    switch (action) {
      case 'edit':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Edit note functionality coming soon!')),
        );
        break;
      case 'delete':
        _showDeleteConfirmation('note', note['title']);
        break;
    }
  }

  void _handleAssignmentAction(String action, Map<String, dynamic> assignment) {
    switch (action) {
      case 'edit':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Edit assignment functionality coming soon!')),
        );
        break;
      case 'submissions':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('View submissions functionality coming soon!')),
        );
        break;
      case 'delete':
        _showDeleteConfirmation('assignment', assignment['title']);
        break;
    }
  }

  void _showDeleteConfirmation(String type, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text('Delete ${type.toUpperCase()}'),
        content: Text('Are you sure you want to delete "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Delete functionality coming soon!'),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _openNoteFullScreen(Map<String, dynamic> note) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              note['title'] ?? 'Note',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 1,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Iconsax.arrow_left, color: AppColors.primary),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note['title'] ?? 'Note',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textMain,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: note['content_type'] == 'announcement'
                          ? AppColors.info.withValues(alpha: 0.08)
                          : AppColors.success.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      note['content_type'] == 'announcement'
                          ? 'ANNOUNCEMENT'
                          : 'NOTE',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                        color: note['content_type'] == 'announcement'
                            ? AppColors.info
                            : AppColors.success,
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Posted: ${_formatDate(note['created_at'])}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    note['description'] ?? 'No content available',
                    style: TextStyle(
                      fontSize: 16.sp,
                      height: 1.6,
                      color: AppColors.textMain,
                    ),
                  ),
                  if (note['file_path'] != null) ...[
                    SizedBox(height: 24.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(Iconsax.document, color: AppColors.primary),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              note['file_path'],
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('PDF viewing coming soon!')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            child: const Text('Open'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAssignmentDetails(Map<String, dynamic> assignment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(assignment['title'] ?? 'Assignment'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                assignment['description'] ?? 'No description available',
                style: const TextStyle(height: 1.5),
              ),
              if (assignment['due_date'] != null) ...[
                SizedBox(height: 16.h),
                Text(
                  'Due: ${_formatDate(assignment['due_date'])}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (assignment['file_path'] != null)
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PDF viewing coming soon!')),
                );
              },
              child: const Text('View Assignment'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSubmissionDialog(Map<String, dynamic> assignment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Row(
          children: [
            Icon(
              Iconsax.document_upload,
              color: AppColors.primary,
              size: 24.sp,
            ),
            SizedBox(width: 12.w),
            const Text('Submit Assignment'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Upload your assignment submission:',
              style: TextStyle(fontSize: 14.sp),
            ),
            SizedBox(height: 20.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  Icon(
                    Iconsax.document_upload,
                    color: AppColors.primary,
                    size: 32.sp,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Tap to select file',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('File upload functionality coming soon!'),
                  backgroundColor: AppColors.info,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: const Text('Upload'),
          ),
        ],
      ),
    );
  }
}
