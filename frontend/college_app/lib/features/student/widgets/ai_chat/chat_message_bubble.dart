import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';

class ChatMessageBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final bool isTyping;
  final bool isMarkdown;

  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.isUser,
    this.isTyping = false,
    this.isMarkdown = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            _buildAIAvatar(),
            SizedBox(width: 12.w),
          ],
          Flexible(
            child: _buildMessageContent(),
          ),
          if (isUser) ...[
            SizedBox(width: 12.w),
            _buildUserAvatar(),
          ],
        ],
      ),
    );
  }

  Widget _buildAIAvatar() {
    return Container(
      width: 40.w,
      height: 40.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10B981), Color(0xFF14B8A6)],
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.3),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Icon(Iconsax.message_text5, color: Colors.white, size: 20.sp),
    );
  }

  Widget _buildUserAvatar() {
    return Container(
      width: 40.w,
      height: 40.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Icon(Iconsax.user, color: Colors.white, size: 20.sp),
    );
  }

  Widget _buildMessageContent() {
    if (isTyping) {
      return _buildTypingIndicator();
    }

    return Container(
      constraints: BoxConstraints(maxWidth: 280.w),
      decoration: BoxDecoration(
        color: isUser ? const Color(0xFF6366F1) : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isUser ? 20.r : 4.r),
          topRight: Radius.circular(isUser ? 4.r : 20.r),
          bottomLeft: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
        boxShadow: [
          BoxShadow(
            color: isUser
                ? const Color(0xFF6366F1).withValues(alpha: 0.2)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isUser ? 20.r : 4.r),
          topRight: Radius.circular(isUser ? 4.r : 20.r),
          bottomLeft: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: isUser || !isMarkdown
                ? Text(
                    message,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: isUser ? Colors.white : AppColors.textMain,
                      height: 1.5,
                    ),
                  )
                : _buildMarkdownContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildMarkdownContent() {
    return MarkdownBody(
      data: message,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(
          fontSize: 15.sp,
          color: AppColors.textMain,
          height: 1.6,
        ),
        h1: TextStyle(
          fontSize: 22.sp,
          fontWeight: FontWeight.w900,
          color: AppColors.textMain,
        ),
        h2: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.w800,
          color: AppColors.textMain,
        ),
        h3: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.textMain,
        ),
        strong: TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.textMain,
        ),
        em: TextStyle(
          fontStyle: FontStyle.italic,
          color: AppColors.textSecondary,
        ),
        code: TextStyle(
          fontSize: 14.sp,
          fontFamily: 'monospace',
          backgroundColor: const Color(0xFFF3F4F6),
          color: const Color(0xFFEF4444),
        ),
        codeblockDecoration: BoxDecoration(
          color: const Color(0xFF1F2937),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFF374151)),
        ),
        codeblockPadding: EdgeInsets.all(16.w),
        blockquote: TextStyle(
          fontSize: 15.sp,
          color: AppColors.textSecondary,
          fontStyle: FontStyle.italic,
        ),
        blockquoteDecoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          border: Border(
            left: BorderSide(color: const Color(0xFF10B981), width: 4.w),
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        blockquotePadding: EdgeInsets.all(12.w),
        listBullet: TextStyle(
          fontSize: 15.sp,
          color: const Color(0xFF10B981),
          fontWeight: FontWeight.bold,
        ),
        tableHead: TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.textMain,
        ),
        tableBody: TextStyle(
          fontSize: 14.sp,
          color: AppColors.textSecondary,
        ),
        tableBorder: TableBorder.all(
          color: AppColors.border,
          width: 1,
          borderRadius: BorderRadius.circular(8.r),
        ),
        a: TextStyle(
          color: const Color(0xFF10B981),
          decoration: TextDecoration.underline,
          fontWeight: FontWeight.w600,
        ),
      ),
      selectable: true,
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDot(delay: 0),
          SizedBox(width: 6.w),
          _buildDot(delay: 200),
          SizedBox(width: 6.w),
          _buildDot(delay: 400),
        ],
      ),
    );
  }

  Widget _buildDot({required int delay}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, -8 * value),
          child: Container(
            width: 8.w,
            height: 8.h,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
      onEnd: () {
        Future.delayed(Duration(milliseconds: delay), () {});
      },
    );
  }
}
