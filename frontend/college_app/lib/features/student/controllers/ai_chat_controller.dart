import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/ai_chat_repository.dart';

class ChatMessage {
  final String content;
  final bool isUser;
  ChatMessage({required this.content, required this.isUser});
}

class AIChatController extends StateNotifier<List<ChatMessage>> {
  final AIChatRepository repo;

  AIChatController(this.repo) : super([]);

  Future<void> sendMessage(String userMessage) async {
    // Append user message and AI "thinking" status
    state = [
      ...state,
      ChatMessage(content: userMessage, isUser: true),
      ChatMessage(content: "Thinking...", isUser: false),
    ];
    try {
      final aiResponse = await repo.sendMessage(userMessage);
      // Replace "Thinking..." with actual AI response
      state = [
        ...state.sublist(0, state.length - 1),
        ChatMessage(content: aiResponse, isUser: false),
      ];
    } catch (e) {
      state = [
        ...state.sublist(0, state.length - 1),
        ChatMessage(content: "Error: $e", isUser: false),
      ];
    }
  }

  void clearChat() {
    state = [];
  }
}
