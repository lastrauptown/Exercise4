import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenAIService {
  static const String apiKey = String.fromEnvironment('OPENAI_API_KEY', defaultValue: '');
  static const String apiUrl = 'https://api.openai.com/v1/chat/completions';

  Future<String?> sendMessage(String message) async {
    try {
      if (apiKey.isEmpty) {
        return "Missing API key. Run with --dart-define=OPENAI_API_KEY=YOUR_KEY";
      }

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          "model": "gpt-4o-mini",
          "messages": [
            {"role": "user", "content": message}
          ],
          "max_tokens": 256,
          "temperature": 0.7
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        try {
          final err = jsonDecode(response.body);
          final msg = err['error']?['message'] ?? 'Request failed';
          return "Error: $msg";
        } catch (_) {
          return "Error: ${response.statusCode}";
        }
      }
    } catch (e) {
      print('Exception: $e');
      return "Error: Something went wrong.";
    }
  }
}
