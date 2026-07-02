class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.rating,
    required this.releaseDate,
    this.posterPath,
  });

  final int id;
  final String title;
  final String overview;
  final double rating;
  final String releaseDate;
  final String? posterPath;

  String get heroTag => 'movie-poster-$id';

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      rating: (json['vote_average'] as num?)?.toDouble() ?? 0,
      releaseDate: json['release_date'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
    );
  }
}
