import 'package:movies/core/state/ui_state.dart';
import 'package:movies/features/home/data/models/movie_model.dart';

class WatchlistState {
  final UiState<List<MovieModel>> moviesState;
  final bool? isInWatchlist;
  final bool isUpdating;
  final String? actionError;

  const WatchlistState({
    this.moviesState = const UiState.initial(),
    this.isInWatchlist,
    this.isUpdating = false,
    this.actionError,
  });

  WatchlistState copyWith({
    UiState<List<MovieModel>>? moviesState,
    bool? isInWatchlist,
    bool? isUpdating,
    String? actionError,
  }) {
    return WatchlistState(
      moviesState: moviesState ?? this.moviesState,
      isInWatchlist: isInWatchlist ?? this.isInWatchlist,
      isUpdating: isUpdating ?? this.isUpdating,
      actionError: actionError,
    );
  }
}
