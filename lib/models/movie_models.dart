class Movie {
  final String id;
  final String title;
  final String? posterPath;
  final String? backdropPath;
  final String overview;
  final double rating;
  final int releaseYear;
  final List<String> genres;
  final List<String> cast;
  final String? director;
  final int runtime;
  final String status;
  final double userRating;
  final String userReview;
  final DateTime dateAdded;
  final DateTime? dateWatched;
  final String userId;

  Movie({
    required this.id,
    required this.title,
    this.posterPath,
    this.backdropPath,
    this.overview = '',
    this.rating = 0.0,
    required this.releaseYear,
    this.genres = const [],
    this.cast = const [],
    this.director,
    this.runtime = 0,
    this.status = 'watchlist',
    this.userRating = 0.0,
    this.userReview = '',
    required this.dateAdded,
    this.dateWatched,
    required this.userId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'posterPath': posterPath,
    'backdropPath': backdropPath,
    'overview': overview,
    'rating': rating,
    'releaseYear': releaseYear,
    'genres': genres,
    'cast': cast,
    'director': director,
    'runtime': runtime,
    'status': status,
    'userRating': userRating,
    'userReview': userReview,
    'dateAdded': dateAdded.toIso8601String(),
    'dateWatched': dateWatched?.toIso8601String(),
    'userId': userId,
  };

  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
    id: json['id'],
    title: json['title'],
    posterPath: json['posterPath'],
    backdropPath: json['backdropPath'],
    overview: json['overview'] ?? '',
    rating: json['rating']?.toDouble() ?? 0.0,
    releaseYear: json['releaseYear'] ?? 2024,
    genres: List<String>.from(json['genres'] ?? []),
    cast: List<String>.from(json['cast'] ?? []),
    director: json['director'],
    runtime: json['runtime'] ?? 0,
    status: json['status'] ?? 'watchlist',
    userRating: json['userRating']?.toDouble() ?? 0.0,
    userReview: json['userReview'] ?? '',
    dateAdded: DateTime.parse(json['dateAdded']),
    dateWatched: json['dateWatched'] != null ? DateTime.parse(json['dateWatched']) : null,
    userId: json['userId'],
  );

  Movie copyWith({
    String? status,
    double? userRating,
    String? userReview,
    DateTime? dateWatched,
  }) {
    return Movie(
      id: id,
      title: title,
      posterPath: posterPath,
      backdropPath: backdropPath,
      overview: overview,
      rating: rating,
      releaseYear: releaseYear,
      genres: genres,
      cast: cast,
      director: director,
      runtime: runtime,
      status: status ?? this.status,
      userRating: userRating ?? this.userRating,
      userReview: userReview ?? this.userReview,
      dateAdded: dateAdded,
      dateWatched: dateWatched ?? this.dateWatched,
      userId: userId,
    );
  }
}