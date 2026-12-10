import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/core/state/ui_state.dart';
import 'package:movies/core/theme/app_colors.dart';
import 'package:movies/features/home/data/models/movie_model.dart';
import 'package:movies/features/movie_details/data/models/movie_details_model.dart';
import 'package:movies/features/movie_details/data/repositories/movie_details_repository.dart';
import 'package:movies/features/movie_details/presentation/bloc/movie_details_bloc.dart';
import 'package:movies/features/movie_details/presentation/bloc/movie_details_event.dart';
import 'package:movies/features/movie_details/presentation/bloc/movie_details_state.dart';
import 'package:movies/features/profile/presentation/bloc/history_bloc.dart';
import 'package:movies/features/profile/presentation/bloc/history_event.dart';
import 'package:movies/features/profile/presentation/bloc/watchlist_bloc.dart';
import 'package:movies/features/profile/presentation/bloc/watchlist_event.dart';
import 'package:movies/features/profile/presentation/bloc/watchlist_state.dart';
import 'package:movies/shared/widgets/movie_card.dart';
import 'package:url_launcher/url_launcher.dart';

class MovieDetailsScreen extends StatelessWidget {
  final int movieId;

  const MovieDetailsScreen({super.key, required this.movieId});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MovieDetailsBloc()..add(GetMovieDetailsEvent(movieId)),
        ),
        BlocProvider(
          create: (_) {
            final bloc = WatchlistBloc();
            if (userId != null) {
              bloc.add(CheckWatchlistEvent(userId: userId, movieId: movieId));
            }
            return bloc;
          },
        ),
        BlocProvider(create: (_) => HistoryBloc()),
      ],
      child: _MovieDetailsView(movieId: movieId, userId: userId),
    );
  }
}

class _MovieDetailsView extends StatelessWidget {
  final int movieId;
  final String? userId;

  const _MovieDetailsView({required this.movieId, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocListener<WatchlistBloc, WatchlistState>(
      listenWhen: (previous, current) => current.actionError != null,
      listener: (context, state) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.actionError!)));
      },
      child: BlocConsumer<MovieDetailsBloc, MovieDetailsState>(
        listener: (context, state) {
          final movie = state.movieState.data;
          final uid = userId;
          if (uid != null && movie != null) {
            context.read<HistoryBloc>().add(
              AddToHistoryEvent(userId: uid, movie: movie.toMovie()),
            );
          }
        },
        builder: (context, state) {
          final movieState = state.movieState;
          if (movieState.status == UiStateStatus.success) {
            return _MovieContent(movie: movieState.data!, userId: userId);
          }
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: switch (movieState.status) {
                UiStateStatus.initial ||
                UiStateStatus.loading => const CircularProgressIndicator(),
                _ => TextButton(
                  onPressed: () => context.read<MovieDetailsBloc>().add(
                    GetMovieDetailsEvent(movieId),
                  ),
                  child: const Text('Could not load movie details. Retry'),
                ),
              },
            ),
          );
        },
      ),
    );
  }
}

class _MovieContent extends StatefulWidget {
  final MovieDetailsModel movie;
  final String? userId;

  const _MovieContent({required this.movie, required this.userId});

  @override
  State<_MovieContent> createState() => _MovieContentState();
}

class _MovieContentState extends State<_MovieContent> {
  late final _suggestions = MovieDetailsRepository().getSuggestions(
    widget.movie.id,
  );

  Future<void> _openTrailer() async {
    final uri = Uri.https('www.youtube.com', '/watch', {
      'v': widget.movie.trailerCode,
    });
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Show the same message if the platform cannot open the trailer.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open the trailer.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final trailer = movie.trailerCode;
    final canPlay = trailer != null && RegExp(r'^[\w-]{11}$').hasMatch(trailer);
    final theme = Theme.of(context);
    final screen = MediaQuery.sizeOf(context);
    final heroHeight = (screen.width * 1.42).clamp(260.0, 640.0);
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: heroHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (movie.largeCoverImage.isNotEmpty)
                    Image.network(
                      movie.largeCoverImage,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (_, _, _) =>
                          const ColoredBox(color: AppColors.surface),
                    ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x33000000),
                          Colors.transparent,
                          AppColors.background,
                        ],
                        stops: [0, 0.28, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: topPadding + 4,
                    left: 8,
                    child: const BackButton(color: AppColors.white),
                  ),
                  if (widget.userId != null)
                    Positioned(
                      top: topPadding + 4,
                      right: 8,
                      child: BlocBuilder<WatchlistBloc, WatchlistState>(
                        builder: (context, state) {
                          final saved = state.isInWatchlist == true;
                          return IconButton(
                            tooltip: saved
                                ? 'Remove from watchlist'
                                : 'Add to watchlist',
                            icon: Icon(
                              saved ? Icons.bookmark : Icons.bookmark_border,
                            ),
                            onPressed: state.isUpdating
                                ? null
                                : () {
                                    final bloc = context.read<WatchlistBloc>();
                                    final uid = widget.userId!;
                                    if (state.isInWatchlist == null) {
                                      bloc.add(
                                        CheckWatchlistEvent(
                                          userId: uid,
                                          movieId: movie.id,
                                        ),
                                      );
                                    } else if (saved) {
                                      bloc.add(
                                        RemoveFromWatchlistEvent(
                                          userId: uid,
                                          movieId: movie.id,
                                        ),
                                      );
                                    } else {
                                      bloc.add(
                                        AddToWatchlistEvent(
                                          userId: uid,
                                          movie: movie.toMovie(),
                                        ),
                                      );
                                    }
                                  },
                          );
                        },
                      ),
                    ),
                  if (canPlay)
                    Align(
                      alignment: const Alignment(0, -0.12),
                      child: IconButton.filled(
                        tooltip: 'Play trailer',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          side: const BorderSide(
                            color: AppColors.white,
                            width: 4,
                          ),
                          fixedSize: const Size.square(76),
                        ),
                        onPressed: _openTrailer,
                        icon: const Icon(Icons.play_arrow_rounded, size: 42),
                      ),
                    ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 4,
                    child: Column(
                      children: [
                        Text(
                          movie.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (movie.year > 0) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${movie.year}',
                            style: const TextStyle(color: AppColors.grey),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SliverList.list(
              children: [
                ElevatedButton(
                  onPressed: canPlay ? _openTrailer : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.red,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(0, 48),
                  ),
                  child: Text(
                    canPlay ? 'Watch Trailer' : 'Trailer unavailable',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (movie.likeCount != null) ...[
                      Expanded(
                        child: _MovieStat(
                          icon: Icons.favorite,
                          value: '${movie.likeCount}',
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: _MovieStat(
                        icon: Icons.access_time_filled,
                        value: movie.runtime > 0 ? '${movie.runtime} min' : '—',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MovieStat(
                        icon: Icons.star,
                        value: movie.rating.toStringAsFixed(1),
                      ),
                    ),
                  ],
                ),
                if (movie.screenshots.isNotEmpty) ...[
                  const _SectionTitle('Screenshots'),
                  for (final url in movie.screenshots)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.network(
                            url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const ColoredBox(
                              color: AppColors.surface,
                              child: Icon(Icons.broken_image_outlined),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
                FutureBuilder<List<MovieModel>>(
                  future: _suggestions,
                  builder: (context, snapshot) {
                    final movies = snapshot.data;
                    if (movies == null || movies.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionTitle('Similar'),
                        GridView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                childAspectRatio: 0.68,
                              ),
                          itemCount: movies.length,
                          itemBuilder: (context, index) {
                            final similar = movies[index];
                            return MovieCard(
                              title: similar.title,
                              imageUrl: similar.mediumCoverImage,
                              rating: similar.rating,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      MovieDetailsScreen(movieId: similar.id),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
                const _SectionTitle('Summary'),
                Text(
                  movie.description.isEmpty
                      ? 'No summary available'
                      : movie.description,
                ),
                if (movie.cast.isNotEmpty) ...[
                  const _SectionTitle('Cast'),
                  for (final actor in movie.cast)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      color: AppColors.surface,
                      child: ListTile(
                        leading: actor.image.isEmpty
                            ? const Icon(Icons.person)
                            : CircleAvatar(
                                foregroundImage: NetworkImage(actor.image),
                                child: const Icon(Icons.person),
                              ),
                        title: Text(actor.name),
                        subtitle: actor.character.isEmpty
                            ? null
                            : Text(actor.character),
                      ),
                    ),
                ],
                if (movie.genres.isNotEmpty) ...[
                  const _SectionTitle('Genres'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final genre in movie.genres)
                        Chip(
                          label: Text(genre),
                          backgroundColor: AppColors.surface,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MovieStat extends StatelessWidget {
  final IconData icon;
  final String value;

  const _MovieStat({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 6),
          Flexible(child: Text(value, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
