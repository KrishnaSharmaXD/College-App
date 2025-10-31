import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/ai_chat_repository.dart';
import '../controllers/ai_chat_controller.dart';

final aiChatRepoProvider = Provider<AIChatRepository>((ref) {
  return AIChatRepository();
});

final aiChatControllerProvider =
    StateNotifierProvider<AIChatController, List<ChatMessage>>((ref) {
  final repository = ref.watch(aiChatRepoProvider);
  return AIChatController(repository);
});
