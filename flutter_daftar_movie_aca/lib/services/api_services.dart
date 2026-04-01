import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://api.themoviedb.org/3";
  static const String apiKey = '19f86f014b2b044aa35f5288c3bea0d8';

  Future<List<Map<String, dynamic>>> getAllMovies() async {
    return _fetchData("$baseUrl/movie/now_playing?api_key=$apiKey");
  }

  Future<List<Map<String, dynamic>>> getTrendingMovies() async {
    return _fetchData("$baseUrl/trending/movie/week?api_key=$apiKey");
  }

  Future<List<Map<String, dynamic>>> getPopularMovies() async {
    return _fetchData("$baseUrl/movie/popular?api_key=$apiKey");
  }

  Future<List<Map<String, dynamic>>> searchMovies(String query) async {
    final encodedQuery = Uri.encodeComponent(query);

    return _fetchData(
      "$baseUrl/search/movie?query=$encodedQuery&api_key=$apiKey",
    );
  }

  Future<List<Map<String, dynamic>>> _fetchData(String url) async {
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['results']);
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch data: $e');
    }
  }
}
