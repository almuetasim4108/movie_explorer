import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/movie.dart';
import 'tmdb_config.dart';

class ApiException implements Exception {
  const ApiException(this.translationKey);

  final String translationKey;

  @override
  String toString() => translationKey;
}

class ApiService {
  ApiService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;
  static const _requestTimeout = Duration(seconds: 12);

  Future<List<Movie>> fetchPopularMovies() async {
    if (!TmdbConfig.hasApiKey) {
      throw const ApiException('error.tmdbApiKeyMissing');
    }

    final uri = Uri.parse('${TmdbConfig.baseUrl}/movie/popular').replace(
      queryParameters: {
        'api_key': TmdbConfig.apiKey,
        'language': 'en-US',
        'page': '1',
      },
    );

    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(_requestTimeout);

    if (response.statusCode != 200) {
      throw const ApiException('error.moviesLoadFailed');
    }

    final decodedBody = jsonDecode(response.body);

    if (decodedBody is! Map<String, dynamic>) {
      throw const ApiException('error.moviesFormat');
    }

    final results = decodedBody['results'];

    if (results is! List) {
      throw const ApiException('error.moviesFormat');
    }

    return results
        .whereType<Map<String, dynamic>>()
        .map(Movie.fromJson)
        .toList();
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
