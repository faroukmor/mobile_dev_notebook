import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String aiModel = 'llama3.2:1b';

Future<String> getAiUrl() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('aiUrl') ?? '';
}

Future<void> saveAiUrl(String url) async {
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

Future<String> askAI(String prompt) async {
  final url = await getAiUrl();
  if (url.isEmpty) throw Exception('Aucune adresse configurée');

  final response = await http
      .post(
        Uri.parse('$url/api/generate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'model': aiModel, 'prompt': prompt, 'stream': false}),
      )
      .timeout(const Duration(seconds: 120));

  if (response.statusCode != 200) {
    throw Exception('Erreur ${response.statusCode}');
  }
  final data = jsonDecode(utf8.decode(response.bodyBytes));
  return data['response'] as String;
}