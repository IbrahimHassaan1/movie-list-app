import 'dart:convert';
import 'package:http/http.dart' as http;
import '../firebase_service.dart';
import '../config.dart';
import '../models/movie_models.dart';


class MovieBackendService {
  final FirebaseService _firebaseService;

  MovieBackendService(this._firebaseService);

  Future<String> _getToken() async {
    await _firebaseService.ensureSignedIn();
    final auth = _firebaseService.authInstance;
    if (auth == null) throw Exception('Firebase not available');
    final user = auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final token = await user.getIdToken();
    if (token == null) throw Exception('Failed to get token');
    return token;
  }

  Future<List<Movie>> searchMovies(String query) async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('${AppConfig.backendUrl}/movies/search?query=${Uri.encodeComponent(query)}'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data as List).map((e) => Movie.fromJson(e)).toList();
    } else {
      throw Exception('Search failed: ${response.body}');
    }
  }

  Future<List<Movie>> getMyMovies({String? status}) async {
    final token = await _getToken();
    final url = status != null
        ? '${AppConfig.backendUrl}/movies?status=$status'
        : '${AppConfig.backendUrl}/movies';

    final response = await http.get(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data as List).map((e) => Movie.fromJson(e)).toList();
    } else {
      throw Exception('Failed to get movies: ${response.body}');
    }
  }

  Future<Movie> addMovie(Movie movie) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('${AppConfig.backendUrl}/movies'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(movie.toJson()),
    );

    if (response.statusCode == 200) {
      return Movie.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add movie: ${response.body}');
    }
  }

  Future<Movie> updateMovieStatus(String movieId, String status) async {
    final token = await _getToken();
    final response = await http.put(
      Uri.parse('${AppConfig.backendUrl}/movies/$movieId/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode == 200) {
      return Movie.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update status: ${response.body}');
    }
  }

  Future<Movie> rateMovie(String movieId, double rating, {String? review}) async {
    final token = await _getToken();
    final response = await http.put(
      Uri.parse('${AppConfig.backendUrl}/movies/$movieId/rate'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'rating': rating, 'review': review ?? ''}),
    );

    if (response.statusCode == 200) {
      return Movie.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to rate movie: ${response.body}');
    }
  }

  Future<void> removeMovie(String movieId) async {
    final token = await _getToken();
    final response = await http.delete(
      Uri.parse('${AppConfig.backendUrl}/movies/$movieId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to remove movie: ${response.body}');
    }
  }
}