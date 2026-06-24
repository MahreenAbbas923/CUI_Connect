import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class GeminiService {
  static String get _apiKey => dotenv.env['GROQ_API_KEY'] ?? '';
  static const String _url = 'https://api.groq.com/openai/v1/chat/completions';

  static Future<String?> _callGroq(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'llama-3.3-70b-versatile',
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.7,
        }),
      );

      print('[Groq] Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['choices'][0]['message']['content'] as String?;
        print('[Groq] Got response: $text');
        return text;
      }
      print('[Groq] Error body: ${response.body}');
      return 'ERROR:${response.statusCode}:${response.body}';
    } catch (e) {
      print('[Groq] Exception: $e');
      return 'ERROR:exception:$e';
    }
  }

  /// Generates a professional event description based on the event title and category.
  static Future<String?> generateEventDescription({
    required String title,
    required String category,
    required String venue,
  }) async {
    final prompt = '''
You are an assistant for a university campus management app called "CUI Connect" at COMSATS University.
Write a short, engaging and professional event description (3-4 sentences max) for a campus society event with the following details:
- Event Title: $title
- Category: $category
- Venue: $venue

The description should be exciting, informative, and encourage students to attend. Do not include headers or bullet points. Just write the paragraph directly.
''';
    return await _callGroq(prompt);
  }

  /// Reviews a society application and returns an AI suggestion with a verdict.
  static Future<String?> reviewSocietyApplication({
    required String societyName,
    required String description,
    required String purpose,
    required String studentName,
    required String department,
  }) async {
    final prompt = '''
You are a university committee AI assistant reviewing a student's request to create a new campus society at COMSATS University (CUI Connect platform).

Review the following society application and give a brief verdict:
- Society Name: $societyName
- Proposed by: $studentName (Department: $department)
- Description: $description
- Purpose/Goals: $purpose

Respond in this exact format:
VERDICT: [APPROVE / REJECT / REVIEW]
REASON: [1-2 sentences explaining your recommendation]

Be fair, concise, and base your decision on whether the society seems legitimate, has a clear purpose, and would benefit the campus community.
''';
    return await _callGroq(prompt);
  }
}
