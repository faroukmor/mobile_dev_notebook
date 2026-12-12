import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// خدمة الاتصال بخادم الذكاء الاصطناعي (Ollama)
class AiService {
  static const String model = 'llama3.2:1b';

  static Future<String> getUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('aiUrl') ?? '';
  }

  static Future<void> saveUrl(String url) async {
    var clean = url.trim();
    while (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    if (clean.isNotEmpty && !clean.startsWith('http')) {
      clean = 'http://$clean';
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('aiUrl', clean);
  }

  static Future<String> ask(String prompt) async {
    final url = await getUrl();
    if (url.isEmpty) throw Exception('No address configured');

    final response = await http
        .post(
          Uri.parse('$url/api/generate'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'model': model, 'prompt': prompt, 'stream': false}),
        )
        .timeout(const Duration(seconds: 120));

    if (response.statusCode != 200) {
      throw Exception('Error ${response.statusCode}');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    return data['response'] as String;
  }

  /// Asks the model to rewrite [text] more clearly.
  static Future<String> improve(String text) {
    return ask(
      'Rewrite the following text to make it clearer and better written. '
      'Return only the rewritten text, with no introduction or comments.\n\n'
      'Text:\n$text',
    );
  }
}
