import 'package:movies/core/network/api_client.dart';
import 'package:movies/features/home/data/models/movie_model.dart';

class HomeDataSource {
  final ApiClient _apiClient;

  HomeDataSource({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<List<MovieModel>> getMovies({
    int limit = 20,
    int page = 1,
    String? genre,
    String? query,
  }) async {
    final data = await _apiClient.get(
      'list_movies.json',
      queryParameters: {
        'limit': limit,
        'page': page,
        'genre': ?genre,
        'query_term': ?query,
      },
    );
    final movies = data['movies'] as List? ?? [];
    return movies
        .map((movie) => MovieModel.fromJson(movie as Map<String, dynamic>))
        .toList();
  }
}
