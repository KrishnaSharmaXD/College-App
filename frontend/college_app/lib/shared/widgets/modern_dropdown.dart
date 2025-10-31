// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../core/theme/colors.dart';

// class ModernDropdown extends StatelessWidget {
//   final String label;
//   final String value;
//   final List<String> items;
//   final ValueChanged<String?> onChanged;
//   final IconData? prefixIcon;

//   const ModernDropdown({
//     Key? key,
//     required this.label,
//     required this.value,
//     required this.items,
//     required this.onChanged,
//     this.prefixIcon,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 14.sp,
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: 8.h),
//         Container(
//           padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12.r),
//             border: Border.all(color: Colors.grey.withAlpha(51)),
//           ),
//           child: DropdownButtonFormField<String>(
//             value: value,
//             decoration: InputDecoration(
//               border: InputBorder.none,
//               contentPadding: EdgeInsets.zero,
//               prefixIcon: prefixIcon != null
//                   ? Icon(
//                       prefixIcon,
//                       color: AppColors.textSecondary,
//                       size: 20.sp,
//                     )
//                   : null,
//             ),
//             items: items.map((item) {
//               return DropdownMenuItem(
//                 value: item,
//                 child: Text(
//                   item.toUpperCase(),
//                   style: TextStyle(
//                     fontSize: 16.sp,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//               );
//             }).toList(),
//             onChanged: onChanged,
//           ),
//         ),
//       ],
//     );
//   }
// }
