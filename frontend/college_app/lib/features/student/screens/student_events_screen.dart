import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../providers/student_providers.dart';
import '../widgets/events/event_filter_bar.dart';
import '../widgets/events/event_card.dart';
import '../widgets/events/empty_events_placeholder.dart';
import '../widgets/events/loading_events_view.dart';
import '../widgets/events/rsvp_dialog.dart';

class StudentEventsScreen extends ConsumerStatefulWidget {
  const StudentEventsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<StudentEventsScreen> createState() => _StudentEventsScreenState();
}

class _StudentEventsScreenState extends ConsumerState<StudentEventsScreen> {
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(studentControllerProvider.notifier).loadEvents();
    });
  }

  Future<void> _refreshEvents() async {
    await ref.read(studentControllerProvider.notifier).loadEvents(
      eventType: _selectedFilter != 'All' ? _selectedFilter : null,
    );
  }

  void _onFilterSelected(String filter) {
    setState(() => _selectedFilter = filter);
    _refreshEvents();
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(studentEventsProvider) ?? [];
    final isLoading = ref.watch(studentLoadingProvider);
    final error = ref.watch(studentErrorProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          // Sliver AppBar with gradient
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
                    colors: [
                      AppColors.primary.withValues(alpha: 0.1),
                      AppColors.info.withValues(alpha: 0.1),
                    ],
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
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF6366F1), Color(0xFF3B82F6)],
                                  ),
                                  borderRadius: BorderRadius.circular(14.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                                      blurRadius: 10.r,
                                      offset: Offset(0, 4.h),
                                    ),
                                  ],
                                ),
                                child: Icon(Iconsax.calendar, color: Colors.white, size: 24.sp),
                              ),
                              SizedBox(width: 16.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Campus Events',
                                      style: TextStyle(
                                        fontSize: 24.sp,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textMain,
                                      ),
                                    ),
                                    Text(
                                      '${events.length} ${events.length == 1 ? 'event' : 'events'} available',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: _refreshEvents,
                                icon: Icon(Iconsax.refresh, color: AppColors.primary, size: 24.sp),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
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
          ),
          
          // Filter Bar
          SliverToBoxAdapter(
            child: EventFilterBar(
              selectedFilter: _selectedFilter,
              onFilterSelected: _onFilterSelected,
            ),
          ),
          
          // Error Display
          if (error != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: _buildErrorCard(error),
              ),
            ),
          
          // Content
          SliverPadding(
            padding: EdgeInsets.all(16.w),
            sliver: isLoading
                ? const SliverToBoxAdapter(child: LoadingEventsView())
                : events.isEmpty
                    ? SliverToBoxAdapter(
                        child: EmptyEventsPlaceholder(selectedFilter: _selectedFilter),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final event = events[index];
                            return Padding(
                              padding: EdgeInsets.only(bottom: 16.h),
                              child: EventCard(
                                event: event,
                                onRSVP: () => showRSVPDialog(context, ref, event, _refreshEvents),
                              ),
                            );
                          },
                          childCount: events.length,
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Iconsax.warning_2, color: AppColors.error, size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              error,
              style: TextStyle(color: AppColors.error, fontSize: 13.sp),
            ),
          ),
          TextButton(
            onPressed: _refreshEvents,
            child: Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
