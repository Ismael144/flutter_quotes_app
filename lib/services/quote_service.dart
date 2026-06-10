import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/quote.dart';

class QuoteService {
  static const String _baseUrl = 'https://dummyjson.com/quotes';

  // Fetch a single random quote from the internet
  static Future<Quote> fetchRandomQuote() async {
    final randomId = Random().nextInt(1470) + 1;
    final response = await http.get(Uri.parse('$_baseUrl/$randomId'));

    if (response.statusCode == 200) {
      // The API responded successfully - decode and return the quote
      final Map<String, dynamic> json = jsonDecode(response.body);
      return Quote.fromJson(json);
    } else {
      throw Exception('Failed to load quote: ${response.statusCode}');
    }
  }
}
