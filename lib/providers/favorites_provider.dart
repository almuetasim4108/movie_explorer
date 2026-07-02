import 'package:flutter/foundation.dart';

import '../models/movie.dart';

class FavoritesProvider extends ChangeNotifier {
  final Map<int, Movie> _favoriteMovies = {};

  List<Movie> get favorites => List.unmodifiable(_favoriteMovies.values);
  bool get hasFavorites => _favoriteMovies.isNotEmpty;

  bool isFavorite(Movie movie) {
    return _favoriteMovies.containsKey(movie.id);
  }

  void toggleFavorite(Movie movie) {
    if (isFavorite(movie)) {
      _favoriteMovies.remove(movie.id);
    } else {
      _favoriteMovies[movie.id] = movie;
    }

    notifyListeners();
  }
}
