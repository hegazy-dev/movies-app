import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/core/state/ui_state.dart';
import 'package:movies/core/theme/app_colors.dart';
import 'package:movies/features/browse/presentation/bloc/browse_bloc.dart';
import 'package:movies/features/browse/presentation/bloc/browse_event.dart';
import 'package:movies/features/browse/presentation/bloc/browse_state.dart';
import 'package:movies/features/movie_details/presentation/screens/movie_details_screen.dart';
import 'package:movies/shared/widgets/movie_card.dart';

class BrowseTab extends StatelessWidget {
  const BrowseTab({super.key});

  static const _genres = [
    'Action',
    'Adventure',
    'Animation',
    'Biography',
    'Comedy',
    'Crime',
    'Documentary',
    'Drama',
    'Family',
    'Fantasy',
    'History',
    'Horror',
    'Music',
    'Mystery',
    'Romance',
    'Sci-Fi',
    'Sport',
    'Thriller',
    'War',
    'Western',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BrowseBloc()..add(GetBrowseMoviesEvent(_genres.first)),
      child: BlocBuilder<BrowseBloc, BrowseState>(
        builder: (context, state) {
          final moviesState = state.moviesState;
          return Column(
            children: [
              const SizedBox(height: 10),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  scrollDirection: Axis.horizontal,
                  itemCount: _genres.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final genre = _genres[index];
                    final selected = state.selectedGenre == genre;
                    return ChoiceChip(
                      label: Text(genre),
                      selected: selected,
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.background
                            : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.transparent,
                      side: const BorderSide(color: AppColors.primary),
                      onSelected: (_) {
                        if (!selected) {
                          context.read<BrowseBloc>().add(
                            GetBrowseMoviesEvent(genre),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: switch (moviesState.status) {
                  UiStateStatus.initial || UiStateStatus.loading =>
                    const Center(child: CircularProgressIndicator()),
                  UiStateStatus.error => Center(
                    child: TextButton(
                      onPressed: () => context.read<BrowseBloc>().add(
                        GetBrowseMoviesEvent(state.selectedGenre),
                      ),
                      child: const Text('Could not load movies. Retry'),
                    ),
                  ),
                  UiStateStatus.empty => Center(
                    child: Text('No ${state.selectedGenre} movies found'),
                  ),
                  UiStateStatus.success => GridView.builder(
                    key: ValueKey(state.selectedGenre),
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.68,
                        ),
                    itemCount: moviesState.data!.length,
                    itemBuilder: (context, index) {
                      final movie = moviesState.data![index];
                      return MovieCard(
                        title: movie.title,
                        imageUrl: movie.mediumCoverImage,
                        rating: movie.rating,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                MovieDetailsScreen(movieId: movie.id),
                          ),
                        ),
                      );
                    },
                  ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
