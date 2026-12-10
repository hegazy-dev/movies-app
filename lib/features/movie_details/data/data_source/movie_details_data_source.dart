import 'package:movies/core/network/api_client.dart';
import 'package:movies/features/home/data/models/movie_model.dart';
import 'package:movies/features/movie_details/data/models/movie_details_model.dart';

class MovieDetailsDataSource {
  final ApiClient _apiClient;

  MovieDetailsDataSource({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<MovieDetailsModel> getMovieDetails(int movieId) async {
    final data = await _apiClient.get(
      'movie_details.json',
      queryParameters: {
        'movie_id': movieId,
        'with_images': true,
        'with_cast': true,
      },
    );
    return MovieDetailsModel.fromJson(data['movie'] as Map<String, dynamic>);
  }

  Future<List<MovieModel>> getSuggestions(int movieId) async {
    final data = await _apiClient.get(
      'movie_suggestions.json',
      queryParameters: {'movie_id': movieId},
    );
    return (data['movies'] as List? ?? [])
        .map((movie) => MovieModel.fromJson(movie as Map<String, dynamic>))
        .toList();
  }
}
