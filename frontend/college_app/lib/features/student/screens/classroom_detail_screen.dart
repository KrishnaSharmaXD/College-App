// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:iconsax/iconsax.dart';
// import 'dart:ui';

// import '../../../core/theme/colors.dart';
// import '../providers/student_providers.dart';
// import '../controllers/student_controller.dart';
// import 'subject_detail_screen.dart';
// import '../widgets/classroom_header_card.dart';
// import '../widgets/circulars_section.dart';
// import '../widgets/subjects_grid.dart';

// class ClassroomDetailScreen extends ConsumerWidget {
//   final Map<String, dynamic> classroom;
//   const ClassroomDetailScreen({Key? key, required this.classroom}) : super(key: key);

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final subjects = ref.watch(classroomSubjectsProvider) ?? [];
//     final circulars = ref.watch(classroomCircularsProvider) ?? [];

//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         title: Text(
//           classroom['name'] ?? 'Classroom',
//           style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
//         ),
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           onPressed: () {
//             ref.read(studentControllerProvider.notifier).clearSelectedClassroom();
//             Navigator.pop(context);
//           },
//           icon: const Icon(Iconsax.arrow_left, color: Colors.white),
//         ),
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [AppColors.aqua.withOpacity(0.1), AppColors.blue.withOpacity(0.1)],
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 ClassroomHeaderCard(classroom: classroom),
//                 const SizedBox(height: 20),
//                 CircularsSection(circulars: circulars),
//                 const SizedBox(height: 20),
//                 SubjectsGrid(subjects: subjects, classroom: classroom),
//                 const SizedBox(height: 100),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
