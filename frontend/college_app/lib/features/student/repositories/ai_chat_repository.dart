import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/storage.dart'; // adjust path if different

class AIChatRepository {
  final StorageService _storageService = StorageService();
  static const String baseUrl = 'http://127.0.0.1:8000/api/ai'; // adjust this for prod

  Future<String> sendMessage(String message) async {
    final accessToken = await _storageService.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/chat'),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"query": message}),
    );
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['content'] ?? "No response from AI.";
    } else {
      throw Exception('Failed to get AI response: ${response.body}');
    }
  }
}
