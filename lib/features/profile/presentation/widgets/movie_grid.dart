import 'package:flutter/material.dart';
import 'package:movies/features/home/data/models/movie_model.dart';
import 'package:movies/features/movie_details/presentation/screens/movie_details_screen.dart';
import 'package:movies/shared/widgets/movie_card.dart';

class MovieGrid extends StatelessWidget {
  final List<MovieModel> movies;
  final VoidCallback onMovieClosed;

  const MovieGrid({
    super.key,
    required this.movies,
    required this.onMovieClosed,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _getCrossAxisCount(context),
        crossAxisSpacing: 12,
        mainAxisSpacing: 10,
        childAspectRatio: 0.68,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];

        return MovieCard(
          title: movie.title,
          rating: movie.rating,
          imageUrl: movie.mediumCoverImage,
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MovieDetailsScreen(movieId: movie.id),
              ),
            );
            if (context.mounted) onMovieClosed();
          },
        );
      },
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width < 600) return 3;
    if (width < 900) return 4;

    return 5;
  }
}
