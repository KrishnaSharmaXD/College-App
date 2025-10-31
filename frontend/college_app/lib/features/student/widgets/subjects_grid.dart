// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:iconsax/iconsax.dart';
// import 'dart:ui';
// import '../../../core/theme/colors.dart';
// import '../controllers/student_controller.dart';
// import '../screens/subject_detail_screen.dart';

// class SubjectsGrid extends ConsumerWidget {
//   final List<Map<String, dynamic>> subjects;
//   final Map<String, dynamic> classroom;
//   const SubjectsGrid({super.key, required this.subjects, required this.classroom});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: AppColors.blue.withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(Iconsax.book5, color: AppColors.blue, size: 20),
//               ),
//               const SizedBox(width: 12),
//               const Text('Subjects', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain)),
//             ],
//           ),
//           const SizedBox(height: 16),
//           if (subjects.isEmpty)
//             Container(
//               padding: const EdgeInsets.all(40),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(color: AppColors.border.withOpacity(0.5)),
//               ),
//               child: Center(
//                 child: Column(
//                   children: const [
//                     Icon(Iconsax.book, color: AppColors.textSecondary, size: 48),
//                     SizedBox(height: 16),
//                     Text('No subjects available', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
//                   ],
//                 ),
//               ),
//             )
//           else
//             GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 12,
//                 mainAxisSpacing: 12,
//                 childAspectRatio: 1.1,
//               ),
//               itemCount: subjects.length,
//               itemBuilder: (context, index) {
//                 final subject = subjects[index];
//                 return _buildSubjectCard(context, ref, subject, index);
//               },
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubjectCard(BuildContext context, WidgetRef ref, Map<String, dynamic> subject, int index) {
//     final colors = [
//       AppColors.blue,
//       AppColors.purple,
//       AppColors.aqua,
//       AppColors.pink,
//       AppColors.indigo,
//       AppColors.warning,
//     ];
//     final color = colors[index % colors.length];

//     return GestureDetector(
//       onTap: () {
//         // ref.read(StudentController.notifier).selectSubject(subject['id']);
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => SubjectDetailScreen(
//               subject: subject,
//               classroom: classroom,
//             ),
//           ),
//         );
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [Colors.white, color.withOpacity(0.1)],
//           ),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: color.withOpacity(0.3)),
//           boxShadow: [
//             BoxShadow(color: color.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 4)),
//           ],
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(20),
//           child: BackdropFilter(
//             filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//             child: Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.7)],
//                 ),
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: color.withOpacity(0.15),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Icon(_getSubjectIcon(subject['name']), color: color, size: 28),
//                   ),
//                   const SizedBox(height: 12),
//                   Text(
//                     subject['name'] ?? 'Subject',
//                     style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   if (subject['code'] != null) ...[
//                     const SizedBox(height: 4),
//                     Text(
//                       subject['code'],
//                       style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
//                     ),
//                   ],
//                   const Spacer(),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       Icon(Iconsax.arrow_right_3, color: color, size: 16),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   IconData _getSubjectIcon(String? name) {
//     if (name == null) return Iconsax.book;
//     final lower = name.toLowerCase();
//     if (lower.contains('math') || lower.contains('calculus')) return Iconsax.calculator;
//     if (lower.contains('physics') || lower.contains('science')) return Iconsax.note;
//     if (lower.contains('chemistry') || lower.contains('chem')) return Iconsax.note2;
//     if (lower.contains('computer') || lower.contains('programming') || lower.contains('code')) return Iconsax.code;
//     if (lower.contains('english') || lower.contains('literature')) return Iconsax.book_1;
//     if (lower.contains('history')) return Iconsax.courthouse;
//     if (lower.contains('biology') || lower.contains('bio')) return Iconsax.hospital;
//     if (lower.contains('art') || lower.contains('design')) return Iconsax.brush;
//     if (lower.contains('music')) return Iconsax.music;
//     if (lower.contains('physical') || lower.contains('sports')) return Iconsax.medal_star;
//     return Iconsax.book;
//   }
// }
