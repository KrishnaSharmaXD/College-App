import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../core/theme/colors.dart';
import '../providers/ai_providers.dart';
import '../widgets/ai_chat/chat_message_bubble.dart';
import '../widgets/ai_chat/ai_input_field.dart';
import '../widgets/ai_chat/suggested_prompts.dart';
import '../widgets/ai_chat/clear_chat_dialog.dart';

class AIAssistantScreen extends ConsumerStatefulWidget {
  const AIAssistantScreen({Key? key}) : super(key: key);

  @override
  ConsumerState createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends ConsumerState
    with SingleTickerProviderStateMixin {
  final ScrollController scrollController = ScrollController();
  final TextEditingController messageController = TextEditingController();
  late AnimationController animationController;
  late Animation pulseAnimation;

  @override
  void initState() {
    super.initState();
    // ✅ Animation only for the pulse effect in AppBar, not for chat messages
    animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    pulseAnimation = Tween(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    messageController.dispose();
    animationController.dispose();
    super.dispose();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future sendMessage(String message) async {
    if (message.trim().isEmpty) return;
    messageController.clear();
    await ref.read(aiChatControllerProvider.notifier).sendMessage(message);
    Future.delayed(const Duration(milliseconds: 120), () => scrollToBottom());
  }

  void showClearChatDialog() {
    showClearChatConfirmDialog(
      context: context,
      onConfirm: () {
        ref.read(aiChatControllerProvider.notifier).clearChat();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatMessages = ref.watch(aiChatControllerProvider);
    if (chatMessages.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 150), () => scrollToBottom());
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Column(
        children: [
          // Stunning Custom AppBar
          _buildCustomAppBar(),
          // Chat Content - ✅ REMOVED FadeTransition wrapper
          Expanded(
            child: chatMessages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: scrollController,
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                    itemCount: chatMessages.length,
                    itemBuilder: (context, index) {
                      final message = chatMessages[index];
                      final isThinking = !message.isUser &&
                          message.content.trim().toLowerCase() == "thinking...";
                      return ChatMessageBubble(
                        message: message.content,
                        isUser: message.isUser,
                        isTyping: isThinking,
                        isMarkdown: !message.isUser,
                      );
                    },
                  ),
          ),
          // Input Field
          AIInputField(
            controller: messageController,
            onSend: sendMessage,
            isLoading: false,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomAppBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF10B981),
            const Color(0xFF14B8A6),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.3),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              // Back Button
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(12.r),
                    child: Padding(
                      padding: EdgeInsets.all(10.w),
                      child: Icon(Icons.arrow_back, color: Colors.white, size: 20.sp),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              // AI Icon with Pulse Animation
              AnimatedBuilder(
                animation: pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: pulseAnimation.value,
                    child: Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(14.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.3),
                            blurRadius: 15.r,
                            spreadRadius: 2.r,
                          ),
                        ],
                      ),
                      child: Icon(Iconsax.message_text5, color: Colors.white, size: 22.sp),
                    ),
                  );
                },
              ),
              SizedBox(width: 14.w),
              // Title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Assistant',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Container(
                          width: 8.w,
                          height: 8.h,
                          decoration: BoxDecoration(
                            color: Colors.greenAccent,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.greenAccent.withValues(alpha: 0.6),
                                blurRadius: 6.r,
                                spreadRadius: 2.r,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Online & Ready',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Clear Chat Button
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: showClearChatDialog,
                    borderRadius: BorderRadius.circular(12.r),
                    child: Padding(
                      padding: EdgeInsets.all(10.w),
                      child: Icon(Iconsax.trash, color: Colors.white, size: 20.sp),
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
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 40.h),
              // Animated AI Icon (only in empty state)
              AnimatedBuilder(
                animation: animationController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + (animationController.value * 0.1),
                    child: Container(
                      padding: EdgeInsets.all(40.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF10B981).withValues(alpha: 0.15),
                            const Color(0xFF14B8A6).withValues(alpha: 0.1),
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10B981).withValues(alpha: 0.2),
                            blurRadius: 30.r,
                            spreadRadius: 5.r,
                          ),
                        ],
                      ),
                      child: Icon(
                        Iconsax.message_text5,
                        color: const Color(0xFF10B981),
                        size: 64.sp,
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 32.h),
              // Welcome Text
              Text(
                'Hey there! 👋',
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textMain,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'I\'m your AI academic assistant.\nAsk me anything about your studies!',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 40.h),
              // Suggested Prompts
              SuggestedPrompts(
                onPromptTap: (prompt) {
                  messageController.text = prompt;
                  sendMessage(prompt);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
