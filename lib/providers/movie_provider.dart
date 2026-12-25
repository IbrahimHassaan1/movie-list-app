import 'package:flutter/material.dart';
import '../firebase_service.dart';
import '../services/movie_backend_service.dart';
import '../models/movie_models.dart';

class MovieProvider extends ChangeNotifier {
  final FirebaseService firebaseService = FirebaseService();
  late MovieBackendService backendService;

  bool _isLoading = false;
  String? _error;
  List<Movie> _movies = [];
  List<Movie> _searchResults = [];
  String _currentFilter = 'all';

  MovieProvider() {
    backendService = MovieBackendService(firebaseService);
    _init();
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Movie> get movies => _movies;
  List<Movie> get searchResults => _searchResults;
  String? get uid => firebaseService.uid;
  String? get email => firebaseService.email;
  bool get isAnonymous => firebaseService.isAnonymous;

  Future<void> _init() async {
    _setLoading(true);
    try {
      await firebaseService.ensureSignedIn();
      await loadMovies();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<void> loadMovies() async {
    try {
      _movies = await backendService.getMyMovies();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> searchMovies(String query) async {
    _setLoading(true);
    try {
      _searchResults = await backendService.searchMovies(query);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addMovie(Movie movie) async {
    try {
      final newMovie = await backendService.addMovie(movie);
      _movies.add(newMovie);
      notifyListeners();
      _setError(null);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  Future<void> updateStatus(String movieId, String status) async {
    try {
      final updatedMovie = await backendService.updateMovieStatus(movieId, status);
      final index = _movies.indexWhere((m) => m.id == movieId);
      if (index != -1) {
        _movies[index] = updatedMovie;
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  Future<void> rateMovie(String movieId, double rating, {String? review}) async {
    try {
      final updatedMovie = await backendService.rateMovie(movieId, rating, review: review);
      final index = _movies.indexWhere((m) => m.id == movieId);
      if (index != -1) {
        _movies[index] = updatedMovie;
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  Future<void> removeMovie(String movieId) async {
    try {
      await backendService.removeMovie(movieId);
      _movies.removeWhere((m) => m.id == movieId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  void filterMovies(String filter) {
    _currentFilter = filter;
    if (filter == 'all') {
      loadMovies();
    } else {
      _movies = _movies.where((m) => m.status == filter).toList();
      notifyListeners();
    }
  }

  Future<void> signIn(String email, String password) async {
    _setLoading(true);
    try {
      await firebaseService.signIn(email, password);
      await loadMovies();
      _setError(null);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signUp(String email, String password) async {
    _setLoading(true);
    try {
      await firebaseService.signUp(email, password);
      await loadMovies();
      _setError(null);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await firebaseService.signOut();
      _movies = [];
      notifyListeners();
      _setError(null);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
}