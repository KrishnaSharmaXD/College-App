import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/colors.dart';

// Provider for theme toggle
final notesThemeModeProvider = StateProvider<bool>((ref) => true); // true = dark

class TopicNotesScreen extends ConsumerWidget {
  final String topicTitle;
  final String notes;
  final String unitTitle;

  const TopicNotesScreen({
    Key? key,
    required this.topicTitle,
    required this.notes,
    required this.unitTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(notesThemeModeProvider);

    // Theme colors
    final bgColor = isDarkMode ? Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final codeColor = isDarkMode ? Color(0xFF2D2D2D) : Color(0xFFF5F5F5);
    final borderColor = isDarkMode ? Colors.white24 : Colors.black12;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              topicTitle,
              style: TextStyle(
                color: textColor,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 2.h),
            Text(
              unitTitle,
              style: TextStyle(
                color: textColor.withOpacity(0.6),
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          // Theme toggle button
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: textColor,
            ),
            onPressed: () {
              ref.read(notesThemeModeProvider.notifier).state = !isDarkMode;
            },
            tooltip: isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(
            top: BorderSide(color: borderColor, width: 1),
          ),
        ),
        child: Markdown(
          data: notes,
          selectable: true,
          // ✅ Removed URL launcher - links will just be displayed as text
          styleSheet: MarkdownStyleSheet(
            // Paragraphs
            p: TextStyle(
              color: textColor,
              fontSize: 15.sp,
              height: 1.7,
              letterSpacing: 0.3,
            ),
            
            // Headings
            h1: TextStyle(
              color: textColor,
              fontSize: 26.sp,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
            h2: TextStyle(
              color: textColor,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
            h3: TextStyle(
              color: textColor,
              fontSize: 19.sp,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
            h4: TextStyle(
              color: textColor,
              fontSize: 17.sp,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
            
            // Code blocks
            code: TextStyle(
              backgroundColor: codeColor,
              color: isDarkMode ? Color(0xFFCE9178) : Color(0xFFD73A49),
              fontSize: 13.sp,
              fontFamily: 'monospace',
            ),
            codeblockDecoration: BoxDecoration(
              color: codeColor,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: borderColor),
            ),
            codeblockPadding: EdgeInsets.all(16.w),
            
            // Lists
            listBullet: TextStyle(
              color: AppColors.primary,
              fontSize: 18.sp,
            ),
            
            // Links (styled but not clickable)
            a: TextStyle(
              color: AppColors.primary,
              decoration: TextDecoration.underline,
            ),
            
            // Blockquotes
            blockquote: TextStyle(
              color: textColor.withOpacity(0.8),
              fontSize: 15.sp,
              fontStyle: FontStyle.italic,
            ),
            blockquoteDecoration: BoxDecoration(
              color: isDarkMode ? Color(0xFF2A2A2A) : Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(4.r),
              border: Border(
                left: BorderSide(color: AppColors.primary, width: 4.w),
              ),
            ),
            blockquotePadding: EdgeInsets.all(16.w),
            
            // Horizontal rule
            horizontalRuleDecoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: borderColor, width: 2),
              ),
            ),
          ),
          padding: EdgeInsets.all(20.w),
        ),
      ),
    );
  }
}
