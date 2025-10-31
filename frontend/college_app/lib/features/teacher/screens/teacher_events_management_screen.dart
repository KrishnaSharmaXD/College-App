import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../providers/teacher_providers.dart';

class TeacherEventsManagementScreen extends ConsumerStatefulWidget {
  const TeacherEventsManagementScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<TeacherEventsManagementScreen> createState() =>
      _TeacherEventsManagementScreenState();
}

class _TeacherEventsManagementScreenState
    extends ConsumerState<TeacherEventsManagementScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _animationController.forward();

    Future.microtask(() {
      ref.read(teacherControllerProvider.notifier).loadTeacherEvents();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _refreshEvents() async {
    await ref.read(teacherControllerProvider.notifier).loadTeacherEvents();
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(teacherEventsProvider) ?? [];
    final isLoading = ref.watch(teacherLoadingProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: isLoading && events.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: const Color(0xFFfa709a),
                          strokeWidth: 3,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Loading events...',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _refreshEvents,
                    color: const Color(0xFFfa709a),
                    child: events.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: EdgeInsets.all(16.w),
                            itemCount: events.length,
                            itemBuilder: (context, index) {
                              return _buildEventCard(events[index]);
                            },
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 90.h),
        child: FloatingActionButton.extended(
          onPressed: _showCreateEventDialog,
          backgroundColor: const Color(0xFFfa709a),
          foregroundColor: Colors.white,
          elevation: 6,
          icon: Icon(Iconsax.add_circle, size: 20.sp),
          label: Text(
            'Create Event',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFfa709a), Color(0xFFfee140)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFfa709a).withValues(alpha: 0.3),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  Iconsax.calendar_edit5,
                  color: Colors.white,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Manage Events',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Create & organize events',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _refreshEvents,
                    borderRadius: BorderRadius.circular(12.r),
                    child: Padding(
                      padding: EdgeInsets.all(10.w),
                      child: Icon(
                        Iconsax.refresh,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(40.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(40.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFfa709a).withValues(alpha: 0.12),
                      const Color(0xFFfee140).withValues(alpha: 0.08),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Iconsax.calendar_add5,
                  size: 64.sp,
                  color: const Color(0xFFfa709a),
                ),
              ),
              SizedBox(height: 32.h),
              Text(
                'No Events Yet',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textMain,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'Create your first event to engage\nstudents and build community!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event) {
    final isActive = event['is_active'] == true;
    final isFeatured = event['is_featured'] == true;
    final title = event['title'] ?? 'Untitled Event';
    final description = event['description'] ?? '';
    final startDate = DateTime.tryParse(event['start_date'] ?? '');
    final location = event['location'] ?? 'TBD';
    final rsvpCount = event['rsvp_count'] ?? 0;

    final gradientColors = isFeatured
        ? [const Color(0xFFfee140), const Color(0xFFfa709a)]
        : [const Color(0xFF667eea), const Color(0xFF764ba2)];

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            gradientColors[0].withValues(alpha: 0.12),
            gradientColors[1].withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: gradientColors[0].withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withValues(alpha: 0.2),
            blurRadius: 15.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showEventAnalytics(event),
          borderRadius: BorderRadius.circular(20.r),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    if (isFeatured)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFfee140), Color(0xFFfa709a)],
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFfee140).withValues(alpha: 0.3),
                              blurRadius: 8.r,
                              offset: Offset(0, 2.h),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Iconsax.star5, color: Colors.white, size: 12.sp),
                            SizedBox(width: 4.w),
                            Text(
                              'FEATURED',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: (isActive ? AppColors.success : AppColors.error)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: (isActive ? AppColors.success : AppColors.error)
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6.w,
                            height: 6.h,
                            decoration: BoxDecoration(
                              color: isActive ? AppColors.success : AppColors.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            isActive ? 'Active' : 'Inactive',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: isActive ? AppColors.success : AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    PopupMenuButton<String>(
                      onSelected: (value) => _handleEventAction(value, event),
                      icon: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: gradientColors[0].withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Iconsax.more,
                          color: gradientColors[0],
                          size: 18.sp,
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Iconsax.edit, size: 16.sp),
                              SizedBox(width: 10.w),
                              const Text('Edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'analytics',
                          child: Row(
                            children: [
                              Icon(Iconsax.chart, size: 16.sp),
                              SizedBox(width: 10.w),
                              const Text('Analytics'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'toggle_featured',
                          child: Row(
                            children: [
                              Icon(Iconsax.star, size: 16.sp),
                              SizedBox(width: 10.w),
                              Text(isFeatured ? 'Remove Featured' : 'Make Featured'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Iconsax.trash, size: 16.sp, color: AppColors.error),
                              SizedBox(width: 10.w),
                              Text('Delete', style: TextStyle(color: AppColors.error)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                // Title
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textMain,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  SizedBox(height: 10.h),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                SizedBox(height: 16.h),

                // Event Info Row
                Wrap(
                  spacing: 16.w,
                  runSpacing: 10.h,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.all(6.w),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: gradientColors,
                            ),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Icon(
                            Iconsax.calendar5,
                            color: Colors.white,
                            size: 12.sp,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          startDate != null
                              ? '${startDate.day}/${startDate.month}/${startDate.year}'
                              : 'Date TBD',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.textMain,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.all(6.w),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: gradientColors,
                            ),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Icon(
                            Iconsax.location5,
                            color: Colors.white,
                            size: 12.sp,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Flexible(
                          child: Text(
                            location,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.textMain,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 14.h),

                // RSVP Info
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.error.withValues(alpha: 0.12),
                        AppColors.error.withValues(alpha: 0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconsax.heart5, color: AppColors.error, size: 14.sp),
                      SizedBox(width: 8.w),
                      Text(
                        '$rsvpCount people interested',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.error,
                          fontWeight: FontWeight.w700,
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

  void _handleEventAction(String action, Map<String, dynamic> event) {
    switch (action) {
      case 'edit':
        _showEditEventDialog(event);
        break;
      case 'analytics':
        _showEventAnalytics(event);
        break;
      case 'toggle_featured':
        _toggleFeaturedStatus(event);
        break;
      case 'delete':
        _showDeleteEventDialog(event);
        break;
    }
  }

  void _showCreateEventDialog() {
    _showEventFormDialog();
  }

  void _showEditEventDialog(Map<String, dynamic> event) {
    _showEventFormDialog(event: event);
  }

  void _showEventFormDialog({Map<String, dynamic>? event}) {
    final isEdit = event != null;
    final titleController = TextEditingController(text: event?['title'] ?? '');
    final descriptionController =
        TextEditingController(text: event?['description'] ?? '');
    final locationController = TextEditingController(text: event?['location'] ?? '');

    DateTime selectedDate = event != null
        ? DateTime.tryParse(event['start_date']) ??
            DateTime.now().add(const Duration(days: 1))
        : DateTime.now().add(const Duration(days: 1));

    String selectedType = event?['event_type'] ?? 'workshop';
    bool isFeatured = event?['is_featured'] ?? false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          title: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFfa709a), Color(0xFFfee140)],
                  ),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  isEdit ? Iconsax.edit : Iconsax.add_circle,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                isEdit ? 'Edit Event' : 'Create Event',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Event Title *',
                    prefixIcon: Icon(Iconsax.edit_2, size: 18.sp),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: const Color(0xFFfa709a), width: 2),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description *',
                    prefixIcon: Icon(Iconsax.document_text, size: 18.sp),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: const Color(0xFFfa709a), width: 2),
                    ),
                  ),
                  maxLines: 3,
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: locationController,
                  decoration: InputDecoration(
                    labelText: 'Location *',
                    prefixIcon: Icon(Iconsax.location, size: 18.sp),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: const Color(0xFFfa709a), width: 2),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: ListTile(
                    leading: Icon(Iconsax.calendar, color: const Color(0xFFfa709a)),
                    title: Text(
                      'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                      style: TextStyle(fontSize: 14.sp),
                    ),
                    trailing: Icon(Iconsax.arrow_right_3, size: 16.sp),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        setState(() => selectedDate = date);
                      }
                    },
                  ),
                ),
                SizedBox(height: 16.h),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Event Type',
                    prefixIcon: Icon(Iconsax.tag, size: 18.sp),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: const Color(0xFFfa709a), width: 2),
                    ),
                  ),
                  items: ['workshop', 'fest', 'competition', 'lecture', 'seminar']
                      .map((type) => DropdownMenuItem(
                            value: type,
                            child: Text(type.toUpperCase()),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => selectedType = value!),
                ),
                SizedBox(height: 8.h),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFfee140).withValues(alpha: 0.1),
                        const Color(0xFFfa709a).withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: const Color(0xFFfee140).withValues(alpha: 0.3),
                    ),
                  ),
                  child: CheckboxListTile(
                    title: Row(
                      children: [
                        Icon(Iconsax.star5, color: const Color(0xFFfee140), size: 16.sp),
                        SizedBox(width: 8.w),
                        const Text('Featured Event'),
                      ],
                    ),
                    value: isFeatured,
                    onChanged: (value) => setState(() => isFeatured = value!),
                    activeColor: const Color(0xFFfa709a),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isNotEmpty &&
                    descriptionController.text.trim().isNotEmpty &&
                    locationController.text.trim().isNotEmpty) {
                  Navigator.pop(context);
                  bool success;
                  if (isEdit) {
                    success = await ref
                        .read(teacherControllerProvider.notifier)
                        .updateEvent(
                          eventId: event['id'],
                          title: titleController.text.trim(),
                          description: descriptionController.text.trim(),
                          eventType: selectedType,
                          startDate: selectedDate,
                          location: locationController.text.trim(),
                          isFeatured: isFeatured,
                        );
                  } else {
                    success = await ref
                        .read(teacherControllerProvider.notifier)
                        .createEvent(
                          title: titleController.text.trim(),
                          description: descriptionController.text.trim(),
                          eventType: selectedType,
                          startDate: selectedDate,
                          location: locationController.text.trim(),
                          isFeatured: isFeatured,
                        );
                  }

                  if (success && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Iconsax.tick_circle, color: Colors.white, size: 18.sp),
                            SizedBox(width: 12.w),
                            Text(isEdit ? 'Event updated!' : 'Event created!'),
                          ],
                        ),
                        backgroundColor: AppColors.success,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    );
                  } else if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Iconsax.close_circle, color: Colors.white, size: 18.sp),
                            SizedBox(width: 12.w),
                            const Text('Failed to save event'),
                          ],
                        ),
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFfa709a),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                isEdit ? 'Update' : 'Create',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleFeaturedStatus(Map<String, dynamic> event) async {
    final success = await ref
        .read(teacherControllerProvider.notifier)
        .toggleFeaturedStatus(event['id']);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Iconsax.tick_circle, color: Colors.white, size: 18.sp),
              SizedBox(width: 12.w),
              const Text('Featured status updated!'),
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
  }

  void _showDeleteEventDialog(Map<String, dynamic> event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.error, AppColors.error.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Iconsax.trash, color: Colors.white, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            const Text('Delete Event'),
          ],
        ),
        content: Text('Are you sure you want to delete "${event['title']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await ref
                  .read(teacherControllerProvider.notifier)
                  .deleteEvent(event['id']);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Iconsax.tick_circle, color: Colors.white, size: 18.sp),
                        SizedBox(width: 12.w),
                        const Text('Event deleted!'),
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
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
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

void _showEventAnalytics(Map<String, dynamic> event) {
  ref.read(teacherControllerProvider.notifier).loadEventAnalytics(event['id']);
  ref.read(teacherControllerProvider.notifier).loadEventRSVPs(event['id']);

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      title: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.gold, AppColors.amber],
              ),
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Iconsax.chart,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'Event Analytics',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18.sp,
                color: AppColors.textMain,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 450.h,
        child: Consumer(
          builder: (context, ref, child) {
            final analytics = ref.watch(eventAnalyticsProvider);
            final rsvps = ref.watch(eventRSVPsProvider) ?? [];

            if (analytics == null) {
              return Center(
                child: CircularProgressIndicator(
                  color: AppColors.gold,
                ),
              );
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.gold.withValues(alpha: 0.08),
                          AppColors.amber.withValues(alpha: 0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Iconsax.calendar5,
                          color: AppColors.gold,
                          size: 20.sp,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            event['title'],
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16.sp,
                              color: AppColors.textMain,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 24.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildAnalyticCard(
                        'Attending',
                        analytics['attending_count'] ?? 0,
                        AppColors.success,
                      ),
                      _buildAnalyticCard(
                        'Maybe',
                        analytics['maybe_count'] ?? 0,
                        AppColors.warning,
                      ),
                      _buildAnalyticCard(
                        'Not Going',
                        analytics['not_attending_count'] ?? 0,
                        AppColors.error,
                      ),
                    ],
                  ),

                  SizedBox(height: 24.h),

                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Iconsax.people,
                          size: 16.sp,
                          color: AppColors.gold,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Recent RSVPs',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.sp,
                            color: AppColors.textMain,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 12.h),

                  if (rsvps.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.h),
                        child: Column(
                          children: [
                            Icon(
                              Iconsax.message_remove,
                              size: 48.sp,
                              color: AppColors.textSecondary.withValues(alpha: 0.5),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'No RSVPs yet',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...rsvps.map((rsvp) {
                      Color statusColor;
                      IconData statusIcon;
                      switch (rsvp['status']) {
                        case 'attending':
                          statusColor = AppColors.success;
                          statusIcon = Iconsax.tick_circle;
                          break;
                        case 'maybe':
                          statusColor = AppColors.warning;
                          statusIcon = Iconsax.information;
                          break;
                        case 'not_attending':
                          statusColor = AppColors.error;
                          statusIcon = Iconsax.close_circle;
                          break;
                        default:
                          statusColor = AppColors.textSecondary;
                          statusIcon = Iconsax.message;
                      }

                      return Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: AppColors.border,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.gold, AppColors.amber],
                                ),
                                borderRadius: BorderRadius.circular(10.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.gold.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Iconsax.user,
                                color: Colors.white,
                                size: 16.sp,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rsvp['user_name'] ?? 'Unknown',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.sp,
                                      color: AppColors.textMain,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Row(
                                    children: [
                                      Icon(
                                        statusIcon,
                                        size: 12.sp,
                                        color: statusColor,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        (rsvp['status'] ?? 'attending')
                                            .toString()
                                            .replaceAll('_', ' ')
                                            .toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w600,
                                          color: statusColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: statusColor.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Icon(
                                statusIcon,
                                color: statusColor,
                                size: 16.sp,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Close',
            style: TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildAnalyticCard(String label, int count, Color color) {
  return Expanded(
    child: Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: color,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              count.toString(),
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textMain,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

}
