import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/core/state/ui_state.dart';
import 'package:movies/features/movie_details/presentation/screens/movie_details_screen.dart';
import 'package:movies/features/profile/presentation/widgets/empty_watchlist.dart';
import 'package:movies/features/search/presentation/bloc/search_bloc.dart';
import 'package:movies/features/search/presentation/bloc/search_event.dart';
import 'package:movies/features/search/presentation/bloc/search_state.dart';
import 'package:movies/shared/widgets/movie_card.dart';

class SearchTab extends StatelessWidget {
  const SearchTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchBloc(),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    context.read<SearchBloc>().add(SearchMoviesEvent(query: query));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Column(
        children: [
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, value, _) => TextField(
              controller: _controller,
              onChanged: _search,
              textInputAction: TextInputAction.search,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _controller.clear();
                          _search('');
                        },
                      ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) {
                final movies = state.moviesState;
                return switch (movies.status) {
                  UiStateStatus.initial => const EmptyWatchlist(
                    label: 'Search for a movie',
                  ),
                  UiStateStatus.loading => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  UiStateStatus.empty => const Center(
                    child: Text('No movies found'),
                  ),
                  UiStateStatus.error => Center(
                    child: TextButton(
                      onPressed: () => _search(_controller.text),
                      child: const Text('Could not load results. Retry'),
                    ),
                  ),
                  UiStateStatus.success => GridView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.only(bottom: 14),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.68,
                        ),
                    itemCount: movies.data!.length,
                    itemBuilder: (context, index) {
                      final movie = movies.data![index];
                      return MovieCard(
                        title: movie.title,
                        imageUrl: movie.mediumCoverImage,
                        rating: movie.rating,
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  MovieDetailsScreen(movieId: movie.id),
                            ),
                          );
                        },
                      );
                    },
                  ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
