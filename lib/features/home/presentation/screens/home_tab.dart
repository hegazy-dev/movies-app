import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/core/constants/app_assets.dart';
import 'package:movies/core/state/ui_state.dart';
import 'package:movies/core/theme/app_colors.dart';
import 'package:movies/features/home/data/models/movie_model.dart';
import 'package:movies/features/home/data/repositories/home_repository.dart';
import 'package:movies/features/home/presentation/bloc/home_bloc.dart';
import 'package:movies/features/home/presentation/bloc/home_event.dart';
import 'package:movies/features/home/presentation/bloc/home_state.dart';
import 'package:movies/features/movie_details/presentation/screens/movie_details_screen.dart';
import 'package:movies/shared/widgets/movie_card.dart';

class HomeTab extends StatefulWidget {
  final VoidCallback onSeeMore;

  const HomeTab({super.key, required this.onSeeMore});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _pageController = PageController(viewportFraction: 0.54);
  late var _actionMovies = HomeRepository().getMovies(genre: 'Action');
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _poster(MovieModel movie) {
    return MovieCard(
      title: movie.title,
      imageUrl: movie.mediumCoverImage,
      rating: movie.rating,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MovieDetailsScreen(movieId: movie.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final moviesState = state.moviesState;

        if (moviesState.status == UiStateStatus.error) {
          return Center(
            child: TextButton(
              onPressed: () => context.read<HomeBloc>().add(GetMoviesEvent()),
              child: const Text('Could not load movies. Retry'),
            ),
          );
        }
        if (moviesState.status == UiStateStatus.empty) {
          return const Center(child: Text('No movies found'));
        }
        final movies = moviesState.data;
        if (movies == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final width = MediaQuery.sizeOf(context).width;
        final backdrop =
            movies[_currentIndex.clamp(0, movies.length - 1)].largeCoverImage;

        return SingleChildScrollView(
          child: Column(
            children: [
              Stack(
                children: [
                  if (backdrop.isNotEmpty)
                    Positioned.fill(
                      child: Image.network(
                        backdrop,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xB3121312),
                            Color(0xD9121312),
                            AppColors.background,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      const SizedBox(height: 8),
                      Image.asset(
                        AppAssets.available,
                        width: width * 0.62,
                        height: 54,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: (width * 0.8).clamp(180.0, 410.0),
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: movies.length,
                          onPageChanged: (index) =>
                              setState(() => _currentIndex = index),
                          itemBuilder: (context, index) => AnimatedScale(
                            scale: _currentIndex == index ? 1.0 : 0.8,
                            duration: const Duration(milliseconds: 180),
                            child: _poster(movies[index]),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Image.asset(
                        AppAssets.watchNow,
                        width: width * 0.82,
                        height: 86,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Text(
                      'Action',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: widget.onSeeMore,
                      child: const Text('See More →'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 172,
                child: FutureBuilder<List<MovieModel>>(
                  future: _actionMovies,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: TextButton(
                          onPressed: () => setState(() {
                            _actionMovies = HomeRepository().getMovies(
                              genre: 'Action',
                            );
                          }),
                          child: const Text(
                            'Could not load action movies. Retry',
                          ),
                        ),
                      );
                    }
                    final actionMovies = snapshot.data;
                    if (actionMovies == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (actionMovies.isEmpty) {
                      return const Center(
                        child: Text('No action movies found'),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      scrollDirection: Axis.horizontal,
                      itemCount: actionMovies.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) => SizedBox(
                        width: 116,
                        child: _poster(actionMovies[index]),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
