// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:iconsax/iconsax.dart';
// import '../../../core/theme/colors.dart';

// class AIInputField extends StatefulWidget {
//   final TextEditingController controller;
//   final Function(String) onSend;
//   final bool isLoading;

//   const AIInputField({
//     Key? key,
//     required this.controller,
//     required this.onSend,
//     this.isLoading = false,
//   }) : super(key: key);

//   @override
//   State<AIInputField> createState() => _AIInputFieldState();
// }

// class _AIInputFieldState extends State<AIInputField>
//     with TickerProviderStateMixin {
//   late AnimationController _pulseController;
//   late Animation<double> _pulseAnimation;
//   bool _canSend = false;

//   @override
//   void initState() {
//     super.initState();
    
//     _pulseController = AnimationController(
//       duration: Duration(milliseconds: 1000),
//       vsync: this,
//     );
    
//     _pulseAnimation = Tween<double>(
//       begin: 1.0,
//       end: 1.1,
//     ).animate(CurvedAnimation(
//       parent: _pulseController,
//       curve: Curves.easeInOut,
//     ));

//     widget.controller.addListener(() {
//       setState(() {
//         _canSend = widget.controller.text.trim().isNotEmpty;
//       });
//     });

//     if (widget.isLoading) {
//       _pulseController.repeat(reverse: true);
//     }
//   }

//   @override
//   void didUpdateWidget(AIInputField oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.isLoading != oldWidget.isLoading) {
//       if (widget.isLoading) {
//         _pulseController.repeat(reverse: true);
//       } else {
//         _pulseController.stop();
//         _pulseController.reset();
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _pulseController.dispose();
//     super.dispose();
//   }

//   void _handleSend() {
//     if (_canSend && !widget.isLoading) {
//       widget.onSend(widget.controller.text);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(16.w),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: Offset(0, -2),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: Row(
//           children: [
//             Expanded(
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: AppColors.background,
//                   borderRadius: BorderRadius.circular(25.r),
//                   border: Border.all(
//                     color: _canSend
//                         ? AppColors.primary.withOpacity(0.3)
//                         : Colors.grey.withOpacity(0.3),
//                     width: 1.5,
//                   ),
//                 ),
//                 child: TextField(
//                   controller: widget.controller,
//                   enabled: !widget.isLoading,
//                   decoration: InputDecoration(
//                     hintText: widget.isLoading
//                         ? 'AI is thinking...'
//                         : 'Ask me anything about your studies...',
//                     hintStyle: TextStyle(
//                       color: AppColors.textSecondary.withOpacity(0.7),
//                       fontSize: 14.sp,
//                     ),
//                     border: InputBorder.none,
//                     contentPadding: EdgeInsets.symmetric(
//                       horizontal: 20.w,
//                       vertical: 12.h,
//                     ),
//                     prefixIcon: Container(
//                       margin: EdgeInsets.all(12.w),
//                       child: Icon(
//                         Iconsax.message_question,
//                         color: AppColors.primary,
//                         size: 20.sp,
//                       ),
//                     ),
//                   ),
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     color: AppColors.textPrimary,
//                   ),
//                   maxLines: 4,
//                   minLines: 1,
//                   textCapitalization: TextCapitalization.sentences,
//                   onSubmitted: (_) => _handleSend(),
//                 ),
//               ),
//             ),
            
//             SizedBox(width: 12.w),
            
//             // Send Button
//             AnimatedBuilder(
//               animation: _pulseAnimation,
//               builder: (context, child) {
//                 return Transform.scale(
//                   scale: widget.isLoading ? _pulseAnimation.value : 1.0,
//                   child: Container(
//                     width: 48.w,
//                     height: 48.w,
//                     decoration: BoxDecoration(
//                       gradient: _canSend || widget.isLoading
//                           ? LinearGradient(
//                               colors: [AppColors.primary, AppColors.info],
//                             )
//                           : LinearGradient(
//                               colors: [
//                                 Colors.grey.withOpacity(0.3),
//                                 Colors.grey.withOpacity(0.3),
//                               ],
//                             ),
//                       borderRadius: BorderRadius.circular(24.r),
//                       boxShadow: _canSend || widget.isLoading
//                           ? [
//                               BoxShadow(
//                                 color: AppColors.primary.withOpacity(0.3),
//                                 blurRadius: 8,
//                                 offset: Offset(0, 2),
//                               ),
//                             ]
//                           : null,
//                     ),
//                     child: Material(
//                       color: Colors.transparent,
//                       child: InkWell(
//                         onTap: _handleSend,
//                         borderRadius: BorderRadius.circular(24.r),
//                         child: Center(
//                           child: widget.isLoading
//                               ? SizedBox(
//                                   width: 20.w,
//                                   height: 20.w,
//                                   child: CircularProgressIndicator(
//                                     strokeWidth: 2,
//                                     valueColor: AlwaysStoppedAnimation<Color>(
//                                       Colors.white,
//                                     ),
//                                   ),
//                                 )
//                               : Icon(
//                                   Iconsax.send_1,
//                                   color: Colors.white,
//                                   size: 20.sp,
//                                 ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
