import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class ChatMessageBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final bool isTyping;
  final bool isMarkdown;

  const ChatMessageBubble({
    required this.message,
    required this.isUser,
    this.isTyping = false,
    this.isMarkdown = false,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isUser ? Colors.blue : Colors.grey[200];
    final textColor = isUser ? Colors.white : Colors.black87;
    return Align(
      alignment:
          isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: isTyping
            ? Text(
                "Thinking...",
                style: TextStyle(
                  fontSize: 15,
                  color: textColor,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w400,
                ),
              )
            : isMarkdown
                ? MarkdownBody(
                    data: message,
                    styleSheet: MarkdownStyleSheet.fromTheme(
                      Theme.of(context),
                    ).copyWith(
                      p: TextStyle(
                        fontSize: 15,
                        color: textColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  )
                : Text(
                    message,
                    style: TextStyle(
                      fontSize: 15,
                      color: textColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
      ),
    );
  }
}
