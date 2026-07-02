import 'package:flutter/foundation.dart';

import '../models/movie.dart';
import '../services/api_service.dart';

class MovieProvider extends ChangeNotifier {
  MovieProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  List<Movie> _popularMovies = [];
  bool _isLoading = false;
  String? _errorKey;

  List<Movie> get popularMovies => List.unmodifiable(_popularMovies);
  bool get isLoading => _isLoading;
  String? get errorKey => _errorKey;
  bool get hasMovies => _popularMovies.isNotEmpty;

  Future<void> fetchPopularMovies() async {
    _setLoading(true);

    try {
      _popularMovies = await _apiService.fetchPopularMovies();
      _errorKey = null;
    } on ApiException catch (error) {
      _errorKey = error.translationKey;
    } catch (_) {
      _errorKey = 'error.moviesLoadFailed';
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
