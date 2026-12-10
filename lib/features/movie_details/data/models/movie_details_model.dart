import 'package:movies/features/home/data/models/movie_model.dart';

class MovieDetailsModel {
  final MovieModel movie;
  final String description;
  final int runtime;
  final int? likeCount;
  final String? trailerCode;
  final List<String> screenshots;
  final List<({String name, String character, String image})> cast;

  const MovieDetailsModel({
    required this.movie,
    required this.description,
    required this.runtime,
    required this.screenshots,
    required this.cast,
    this.likeCount,
    this.trailerCode,
  });

  int get id => movie.id;
  String get title => movie.title;
  int get year => movie.year;
  List<String> get genres => movie.genres;
  String get largeCoverImage => movie.largeCoverImage.isEmpty
      ? movie.mediumCoverImage
      : movie.largeCoverImage;
  double get rating => movie.rating;
  MovieModel toMovie() => movie;

  factory MovieDetailsModel.fromJson(Map<String, dynamic> json) {
    return MovieDetailsModel(
      movie: MovieModel.fromJson(json),
      description: json['description_full'] as String? ?? '',
      runtime: json['runtime'] as int? ?? 0,
      likeCount: json['like_count'] as int?,
      trailerCode: json['yt_trailer_code'] as String?,
      screenshots: [
        json['large_screenshot_image1'],
        json['large_screenshot_image2'],
        json['large_screenshot_image3'],
      ].whereType<String>().where((url) => url.isNotEmpty).toList(),
      cast: [
        for (final actor
            in (json['cast'] as List? ?? []).whereType<Map<String, dynamic>>())
          if (actor['name'] is String)
            (
              name: actor['name'] as String,
              character: actor['character_name'] as String? ?? '',
              image: actor['url_small_image'] as String? ?? '',
            ),
      ],
    );
  }
}
