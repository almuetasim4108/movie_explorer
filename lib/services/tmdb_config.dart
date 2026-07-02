class TmdbConfig {
  const TmdbConfig._();

  static const _dartDefineApiKey = String.fromEnvironment('TMDB_API_KEY');
  static const _defaultApiKey = 'ced893c925834fc24304b8e0bd91c905';
  static const baseUrl = 'https://api.themoviedb.org/3';
  static const imageBaseUrl = 'https://image.tmdb.org/t/p';

  static String get apiKey {
    return _dartDefineApiKey.isNotEmpty ? _dartDefineApiKey : _defaultApiKey;
  }

  static bool get hasApiKey => apiKey.isNotEmpty;

  static String posterUrl(String? posterPath, {String size = 'w500'}) {
    if (posterPath == null || posterPath.isEmpty) {
      return '';
    }

    return '$imageBaseUrl/$size$posterPath';
  }
}
