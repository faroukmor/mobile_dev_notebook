import 'dart:convert';
import 'package:http/http.dart' as http;

/// خدمة جلب الاقتباسات العشوائية
class QuoteService {
  static Future<String> fetchRandomQuote() async {
    final response = await http
        .get(Uri.parse('https://dummyjson.com/quotes/random'))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw Exception('خطأ في الخادم');
    }

    final data = jsonDecode(response.body);
    final quote = '“${data['quote']}” — ${data['author']}';
    return quote;
  }
}