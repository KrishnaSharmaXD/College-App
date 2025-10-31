// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:iconsax/iconsax.dart';
// import '../../../core/theme/colors.dart';

// class SubjectDetailScreen extends ConsumerStatefulWidget {
//   final Map<String, dynamic> subject;
//   final Map<String, dynamic> classroom;

//   const SubjectDetailScreen({
//     Key? key,
//     required this.subject,
//     required this.classroom,
//   }) : super(key: key);

//   @override
//   ConsumerState<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
// }

// class _SubjectDetailScreenState extends ConsumerState<SubjectDetailScreen>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;

//   // Mock data for now (will be replaced with real APIs later)
//   final List<Map<String, dynamic>> _mockNotes = [
//     {
//       'id': 1,
//       'title': 'Introduction to Flutter',
//       'description': 'Basic concepts and setup guide for Flutter development',
//       'created_at': '2025-09-01T10:00:00',
//       'type': 'note',
//       'file_path': null,
//     },
//     {
//       'id': 2,
//       'title': 'Week 2 Announcement',
//       'description': 'Important updates for this week\'s classes',
//       'created_at': '2025-09-02T14:30:00',
//       'type': 'announcement',
//       'file_path': null,
//     },
//   ];

//   final List<Map<String, dynamic>> _mockAssignments = [
//     {
//       'id': 1,
//       'title': 'Flutter Basics Assignment',
//       'description': 'Create a simple Flutter app with navigation',
//       'created_at': '2025-09-01T10:00:00',
//       'due_date': '2025-09-15T23:59:59',
//       'status': 'pending', // pending, submitted, graded
//       'file_path': 'flutter_assignment_1.pdf',
//     },
//     {
//       'id': 2,
//       'title': 'Widget Tree Exercise',
//       'description': 'Understand and implement complex widget hierarchies',
//       'created_at': '2025-09-03T09:00:00',
//       'due_date': '2025-09-20T23:59:59',
//       'status': 'not_started',
//       'file_path': 'widget_exercise.pdf',
//     },
//   ];

//   final List<Map<String, dynamic>> _mockChatMessages = [
//     {
//       'id': 1,
//       'message': 'Hello Sir, I have a doubt about State Management in Flutter',
//       'sender_type': 'student',
//       'sent_at': '2025-09-04T15:30:00',
//       'is_read': true,
//     },
//     {
//       'id': 2,
//       'message': 'Sure! State management is crucial. Are you familiar with setState?',
//       'sender_type': 'teacher',
//       'sent_at': '2025-09-04T15:45:00',
//       'is_read': true,
//     },
//     {
//       'id': 3,
//       'message': 'Yes sir, but when should I use Provider vs Riverpod?',
//       'sender_type': 'student',
//       'sent_at': '2025-09-04T16:00:00',
//       'is_read': false,
//     },
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               widget.subject['name'] ?? 'Subject',
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 color: AppColors.primary,
//                 fontSize: 18.sp,
//               ),
//             ),
//             Text(
//               widget.classroom['name'] ?? 'Classroom',
//               style: TextStyle(
//                 fontSize: 12.sp,
//                 color: AppColors.textSecondary,
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: Colors.white,
//         elevation: 2,
//         leading: IconButton(
//           onPressed: () => Navigator.pop(context),
//           icon: Icon(
//             Iconsax.arrow_left,
//             color: AppColors.primary,
//           ),
//         ),
//         bottom: TabBar(
//           controller: _tabController,
//           tabs: [
//             Tab(
//               icon: Icon(Iconsax.document_text, size: 18.sp),
//               text: 'Notes',
//             ),
//             // Tab(
//             //   icon: Icon(Iconsax.task_square, size: 18.sp),
//             //   text: 'Assignments',
//             // ),
//             // Tab(
//             //   icon: Icon(Iconsax.message, size: 18.sp),
//             //   text: 'Doubt Chat',
//             // ),
//             Tab(
//               icon: Icon(Iconsax.calendar_1, size: 18.sp),
//               text: 'Schedule',
//             ),
//           ],
//           labelColor: AppColors.primary,
//           unselectedLabelColor: AppColors.textSecondary,
//           indicatorColor: AppColors.primary,
//           labelStyle: TextStyle(
//             fontSize: 11.sp,
//             fontWeight: FontWeight.w600,
//           ),
//           unselectedLabelStyle: TextStyle(
//             fontSize: 11.sp,
//             fontWeight: FontWeight.w400,
//           ),
//         ),
//       ),
//       body: TabBarView(
//         controller: _tabController,
//         children: [
//           // Notes & Announcements Tab
//           _buildNotesTab(),
//           // Assignments Tab
//           _buildAssignmentsTab(),
//           // Doubt Chat Tab
//           // _buildDoubtChatTab(),
//           // Schedule Tab
//           // _buildScheduleTab(),
//         ],
//       ),
//     );
//   }

//   Widget _buildNotesTab() {
//     return ListView.builder(
//       padding: EdgeInsets.all(16.w),
//       itemCount: _mockNotes.length,
//       itemBuilder: (context, index) {
//         final note = _mockNotes[index];
//         return _buildNoteCard(note);
//       },
//     );
//   }

//   Widget _buildNoteCard(Map<String, dynamic> note) {
//     final isAnnouncement = note['type'] == 'announcement';
//     final color = isAnnouncement ? AppColors.info : AppColors.success;
//     final icon = isAnnouncement ? Iconsax.notification : Iconsax.document_text;

//     return Container(
//       margin: EdgeInsets.only(bottom: 16.h),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16.r),
//         border: Border.all(color: color.withAlpha(51)),
//         boxShadow: [
//           BoxShadow(
//             color: color.withAlpha(25),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: () => _showNoteDetails(note),
//           borderRadius: BorderRadius.circular(16.r),
//           child: Padding(
//             padding: EdgeInsets.all(16.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: EdgeInsets.all(8.w),
//                       decoration: BoxDecoration(
//                         color: color.withAlpha(20),
//                         borderRadius: BorderRadius.circular(8.r),
//                       ),
//                       child: Icon(
//                         icon,
//                         color: color,
//                         size: 18.sp,
//                       ),
//                     ),
//                     SizedBox(width: 12.w),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             note['title'] ?? 'Note',
//                             style: TextStyle(
//                               fontSize: 16.sp,
//                               fontWeight: FontWeight.bold,
//                               color: AppColors.textPrimary,
//                             ),
//                           ),
//                           SizedBox(height: 2.h),
//                           Text(
//                             _formatDate(note['created_at']),
//                             style: TextStyle(
//                               fontSize: 11.sp,
//                               color: AppColors.textSecondary,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Container(
//                       padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
//                       decoration: BoxDecoration(
//                         color: color,
//                         borderRadius: BorderRadius.circular(8.r),
//                       ),
//                       child: Text(
//                         isAnnouncement ? 'ANNOUNCEMENT' : 'NOTE',
//                         style: TextStyle(
//                           fontSize: 9.sp,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 if (note['description'] != null) ...[
//                   SizedBox(height: 12.h),
//                   Text(
//                     note['description'],
//                     style: TextStyle(
//                       fontSize: 14.sp,
//                       color: AppColors.textPrimary,
//                       height: 1.4,
//                     ),
//                     maxLines: 3,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//                 SizedBox(height: 12.h),
//                 Row(
//                   children: [
//                     if (note['file_path'] != null) ...[
//                       Icon(
//                         Iconsax.document,
//                         color: color,
//                         size: 14.sp,
//                       ),
//                       SizedBox(width: 4.w),
//                       Text(
//                         'PDF Attached',
//                         style: TextStyle(
//                           fontSize: 12.sp,
//                           color: color,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                       Spacer(),
//                     ] else
//                       Spacer(),
//                     Text(
//                       'Tap to read more',
//                       style: TextStyle(
//                         fontSize: 11.sp,
//                         color: AppColors.textSecondary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildAssignmentsTab() {
//     return ListView.builder(
//       padding: EdgeInsets.all(16.w),
//       itemCount: _mockAssignments.length,
//       itemBuilder: (context, index) {
//         final assignment = _mockAssignments[index];
//         return _buildAssignmentCard(assignment);
//       },
//     );
//   }

//   Widget _buildAssignmentCard(Map<String, dynamic> assignment) {
//     final status = assignment['status'] ?? 'not_started';
//     Color statusColor;
//     IconData statusIcon;
//     String statusText;

//     switch (status) {
//       case 'submitted':
//         statusColor = AppColors.info;
//         statusIcon = Iconsax.tick_circle;
//         statusText = 'SUBMITTED';
//         break;
//       case 'graded':
//         statusColor = AppColors.success;
//         statusIcon = Iconsax.award;
//         statusText = 'GRADED';
//         break;
//       case 'pending':
//         statusColor = Colors.orange;
//         statusIcon = Iconsax.clock;
//         statusText = 'PENDING';
//         break;
//       default:
//         statusColor = AppColors.error;
//         statusIcon = Iconsax.warning_2;
//         statusText = 'NOT STARTED';
//     }

//     final dueDate = DateTime.parse(assignment['due_date']);
//     final now = DateTime.now();
//     final daysLeft = dueDate.difference(now).inDays;
//     final isOverdue = daysLeft < 0;

//     return Container(
//       margin: EdgeInsets.only(bottom: 16.h),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16.r),
//         border: Border.all(color: statusColor.withAlpha(51)),
//         boxShadow: [
//           BoxShadow(
//             color: statusColor.withAlpha(25),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: () => _showAssignmentDetails(assignment),
//           borderRadius: BorderRadius.circular(16.r),
//           child: Padding(
//             padding: EdgeInsets.all(16.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: EdgeInsets.all(8.w),
//                       decoration: BoxDecoration(
//                         color: statusColor.withAlpha(20),
//                         borderRadius: BorderRadius.circular(8.r),
//                       ),
//                       child: Icon(
//                         statusIcon,
//                         color: statusColor,
//                         size: 18.sp,
//                       ),
//                     ),
//                     SizedBox(width: 12.w),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             assignment['title'] ?? 'Assignment',
//                             style: TextStyle(
//                               fontSize: 16.sp,
//                               fontWeight: FontWeight.bold,
//                               color: AppColors.textPrimary,
//                             ),
//                           ),
//                           SizedBox(height: 2.h),
//                           Text(
//                             'Posted: ${_formatDate(assignment['created_at'])}',
//                             style: TextStyle(
//                               fontSize: 11.sp,
//                               color: AppColors.textSecondary,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Container(
//                       padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
//                       decoration: BoxDecoration(
//                         color: statusColor,
//                         borderRadius: BorderRadius.circular(8.r),
//                       ),
//                       child: Text(
//                         statusText,
//                         style: TextStyle(
//                           fontSize: 9.sp,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 12.h),
//                 if (assignment['description'] != null) ...[
//                   Text(
//                     assignment['description'],
//                     style: TextStyle(
//                       fontSize: 14.sp,
//                       color: AppColors.textPrimary,
//                       height: 1.4,
//                     ),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   SizedBox(height: 12.h),
//                 ],
                
//                 // Due date info
//                 Container(
//                   padding: EdgeInsets.all(12.w),
//                   decoration: BoxDecoration(
//                     color: isOverdue ? AppColors.error.withAlpha(20) : statusColor.withAlpha(10),
//                     borderRadius: BorderRadius.circular(8.r),
//                     border: Border.all(
//                       color: isOverdue ? AppColors.error.withAlpha(51) : statusColor.withAlpha(51),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(
//                         Iconsax.calendar_1,
//                         color: isOverdue ? AppColors.error : statusColor,
//                         size: 14.sp,
//                       ),
//                       SizedBox(width: 8.w),
//                       Text(
//                         'Due: ${_formatDate(assignment['due_date'])}',
//                         style: TextStyle(
//                           fontSize: 12.sp,
//                           fontWeight: FontWeight.w500,
//                           color: isOverdue ? AppColors.error : statusColor,
//                         ),
//                       ),
//                       Spacer(),
//                       if (isOverdue) ...[
//                         Text(
//                           'OVERDUE',
//                           style: TextStyle(
//                             fontSize: 10.sp,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.error,
//                           ),
//                         ),
//                       ] else if (daysLeft <= 3) ...[
//                         Text(
//                           '$daysLeft days left',
//                           style: TextStyle(
//                             fontSize: 10.sp,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.orange,
//                           ),
//                         ),
//                       ] else ...[
//                         Text(
//                           '$daysLeft days left',
//                           style: TextStyle(
//                             fontSize: 10.sp,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.success,
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
                
//                 if (status != 'submitted' && status != 'graded') ...[
//                   SizedBox(height: 12.h),
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton.icon(
//                       onPressed: () => _showSubmissionDialog(assignment),
//                       icon: Icon(Iconsax.document_upload, size: 16.sp),
//                       label: Text('Upload Submission'),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.primary,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8.r),
//                         ),
//                         padding: EdgeInsets.symmetric(vertical: 8.h),
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildScheduleTab() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Iconsax.calendar_1,
//             color: AppColors.textSecondary,
//             size: 64.sp,
//           ),
//           SizedBox(height: 16.h),
//           Text(
//             'Class Schedule',
//             style: TextStyle(
//               fontSize: 18.sp,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textPrimary,
//             ),
//           ),
//           SizedBox(height: 8.h),
//           Text(
//             'Subject schedule will appear here',
//             style: TextStyle(
//               fontSize: 14.sp,
//               color: AppColors.textSecondary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDate(String? dateStr) {
//     if (dateStr == null) return 'Unknown';
//     try {
//       final date = DateTime.parse(dateStr);
//       return '${date.day}/${date.month}/${date.year}';
//     } catch (e) {
//       return 'Invalid date';
//     }
//   }

//   String _formatTime(String? dateStr) {
//     if (dateStr == null) return 'Unknown';
//     try {
//       final date = DateTime.parse(dateStr);
//       return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
//     } catch (e) {
//       return 'Invalid time';
//     }
//   }

//   void _showNoteDetails(Map<String, dynamic> note) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16.r),
//         ),
//         title: Text(note['title'] ?? 'Note'),
//         content: SingleChildScrollView(
//           child: Text(
//             note['description'] ?? 'No content available',
//             style: TextStyle(height: 1.5),
//           ),
//         ),
//         actions: [
//           if (note['file_path'] != null)
//             TextButton(
//               onPressed: () {
//                 // TODO: Open PDF
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text('PDF viewing coming soon!')),
//                 );
//               },
//               child: Text('Open PDF'),
//             ),
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showAssignmentDetails(Map<String, dynamic> assignment) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16.r),
//         ),
//         title: Text(assignment['title'] ?? 'Assignment'),
//         content: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 assignment['description'] ?? 'No description available',
//                 style: TextStyle(height: 1.5),
//               ),
//               SizedBox(height: 16.h),
//               Text(
//                 'Due: ${_formatDate(assignment['due_date'])}',
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.primary,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           if (assignment['file_path'] != null)
//             TextButton(
//               onPressed: () {
//                 // TODO: Open assignment PDF
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text('PDF viewing coming soon!')),
//                 );
//               },
//               child: Text('View Assignment'),
//             ),
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showSubmissionDialog(Map<String, dynamic> assignment) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16.r),
//         ),
//         title: Row(
//           children: [
//             Icon(
//               Iconsax.document_upload,
//               color: AppColors.primary,
//               size: 24.sp,
//             ),
//             SizedBox(width: 12.w),
//             Text('Submit Assignment'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               'Upload your assignment submission:',
//               style: TextStyle(fontSize: 14.sp),
//             ),
//             SizedBox(height: 20.h),
//             Container(
//               width: double.infinity,
//               padding: EdgeInsets.all(20.w),
//               decoration: BoxDecoration(
//                 color: AppColors.background,
//                 borderRadius: BorderRadius.circular(12.r),
//                 border: Border.all(color: AppColors.primary.withAlpha(51)),
//               ),
//               child: Column(
//                 children: [
//                   Icon(
//                     Iconsax.document_upload,
//                     color: AppColors.primary,
//                     size: 32.sp,
//                   ),
//                   SizedBox(height: 8.h),
//                   Text(
//                     'Tap to select file',
//                     style: TextStyle(
//                       fontSize: 14.sp,
//                       color: AppColors.primary,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text('File upload functionality coming soon!'),
//                   backgroundColor: AppColors.info,
//                 ),
//               );
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.primary,
//               foregroundColor: Colors.white,
//             ),
//             child: Text('Upload'),
//           ),
//         ],
//       ),
//     );
//   }
// }
