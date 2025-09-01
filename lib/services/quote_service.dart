import 'dart:convert';
import 'package:http/http.dart' as http;

class QuoteService {
  Future<String> fetchDailyQuote() async {
    final response = await http.get(Uri.parse('https://api.quotable.io/random'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['content'];
    } else {
      return 'Stay consistent. Progress is built daily.';
    }
  }
}