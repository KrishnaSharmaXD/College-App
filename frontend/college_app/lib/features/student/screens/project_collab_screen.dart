import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../providers/student_providers.dart';
import '../widgets/project/project_header.dart';
import '../widgets/project/my_project_card.dart';
import '../widgets/project/other_project_card.dart';
import '../widgets/project/empty_projects_placeholder.dart';
import '../widgets/project/loading_card.dart';
import '../widgets/project/error_card.dart';
import '../widgets/project/create_project_dialog.dart';
import '../widgets/project/interest_dialog.dart';
import '../widgets/project/interests_list_dialog.dart';

class ProjectCollabScreen extends ConsumerStatefulWidget {
  const ProjectCollabScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProjectCollabScreen> createState() => _ProjectCollabScreenState();
}

class _ProjectCollabScreenState extends ConsumerState<ProjectCollabScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      if (mounted && !_hasInitialized) {
        _loadAllData();
        _hasInitialized = true;
      }
    });
  }

  Future<void> _loadAllData() async {
    if (!mounted) return;
    await ref.read(studentControllerProvider.notifier).refreshAllProjectData();
  }

  int? get _currentUserId {
    final user = ref.watch(currentStudentProvider);
    return user?.id;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final allProjects = ref.watch(projectsProvider) ?? [];
    final isLoading = ref.watch(studentLoadingProvider);
    final error = ref.watch(studentErrorProvider);
    final currentUserId = _currentUserId;

    final myProjects = allProjects.where((p) => p['created_by'] == currentUserId).toList();
    final otherProjects = allProjects.where((p) => p['created_by'] != currentUserId).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: RefreshIndicator(
        onRefresh: _loadAllData,
        color: AppColors.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              floating: true,
              pinned: true,
              backgroundColor: Colors.white,
              elevation: 0,
              expandedHeight: 120.h,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primary.withValues(alpha: 0.1), AppColors.success.withValues(alpha: 0.1)],
                    ),
                  ),
                  child: ClipRRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: EdgeInsets.all(20.w),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12.w),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)]),
                                    borderRadius: BorderRadius.circular(14.r),
                                    boxShadow: [BoxShadow(color: const Color(0xFF6366F1).withValues(alpha: 0.3), blurRadius: 10.r, offset: Offset(0, 4.h))],
                                  ),
                                  child: Icon(Iconsax.code, color: Colors.white, size: 24.sp),
                                ),
                                SizedBox(width: 16.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Project Collab', style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w900, color: AppColors.textMain)),
                                      Text('Find teammates & build together', style: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    await _loadAllData();
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Refreshed!'), backgroundColor: AppColors.success, duration: const Duration(seconds: 1)));
                                    }
                                  },
                                  icon: Icon(Iconsax.refresh, color: AppColors.primary, size: 24.sp),
                                  style: IconButton.styleFrom(backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r))),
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
            ),
            SliverPadding(
              padding: EdgeInsets.all(16.w),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (error != null) ...[
                    ErrorCard(error: error, onRetry: _loadAllData),
                    SizedBox(height: 16.h),
                  ],
                  if (isLoading) ...[
                    const LoadingCard(),
                  ] else ...[
                    if (myProjects.isNotEmpty) ...[
                      ProjectHeader(title: 'Your Projects', count: myProjects.length, isMyProjects: true),
                      SizedBox(height: 16.h),
                      ...myProjects.map((project) => Padding(
                        padding: EdgeInsets.only(bottom: 16.h),
                        child: MyProjectCard(project: project, onAction: _handleMyProjectAction),
                      )),
                      SizedBox(height: 24.h),
                    ],
                    ProjectHeader(title: 'Discover Projects', count: otherProjects.length, isMyProjects: false),
                    SizedBox(height: 16.h),
                    if (otherProjects.isEmpty)
                      const EmptyProjectsPlaceholder()
                    else
                      ...otherProjects.map((project) => Padding(
                        padding: EdgeInsets.only(bottom: 16.h),
                        child: OtherProjectCard(project: project, onShowInterest: () => showInterestDialog(context, ref, project)),
                      )),
                  ],
                  SizedBox(height: 100.h),
                ]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(myProjects.isNotEmpty),
    );
  }

  Widget _buildFloatingActionButton(bool hasMyProject) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(colors: hasMyProject ? [AppColors.info, AppColors.purple] : [AppColors.primary, AppColors.success]),
        boxShadow: [BoxShadow(color: (hasMyProject ? AppColors.info : AppColors.primary).withValues(alpha: 0.4), blurRadius: 15.r, offset: Offset(0, 8.h))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (hasMyProject) {
              _showActiveProjectDialog();
            } else {
              showCreateProjectDialog(context, ref, _loadAllData);
            }
          },
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(hasMyProject ? Iconsax.info_circle : Iconsax.add, color: Colors.white, size: 22.sp),
                SizedBox(width: 10.w),
                Text(hasMyProject ? 'Active Project' : 'Create Project', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleMyProjectAction(String action, Map<String, dynamic> project) {
    switch (action) {
      case 'view_interests':
        showInterestsListDialog(context, ref);
        break;
      case 'delete':
        _showDeleteDialog(project);
        break;
    }
  }

  void _showDeleteDialog(Map<String, dynamic> project) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Row(
          children: [Icon(Iconsax.warning_2, color: AppColors.error, size: 24.sp), SizedBox(width: 12.w), const Text('Delete Project')],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Are you sure you want to delete this project?'),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12.r), border: Border.all(color: AppColors.error.withValues(alpha: 0.3))),
              child: Row(
                children: [Icon(Iconsax.code, color: AppColors.error, size: 18.sp), SizedBox(width: 10.w), Expanded(child: Text(project['title'] ?? '', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: AppColors.error)))],
              ),
            ),
            SizedBox(height: 12.h),
            Text('This action cannot be undone.', style: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await ref.read(studentControllerProvider.notifier).deleteProject(project);
              if (mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Row(children: [Icon(Iconsax.tick_circle, color: Colors.white, size: 18.sp), SizedBox(width: 10.w), const Text('Project deleted!')]), backgroundColor: AppColors.success));
                  await _loadAllData();
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r))),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showActiveProjectDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Row(children: [Icon(Iconsax.info_circle, color: AppColors.info, size: 24.sp), SizedBox(width: 12.w), const Text('Active Project')]),
        content: const Text('You already have an active project. Delete it first to create a new one.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }
}
