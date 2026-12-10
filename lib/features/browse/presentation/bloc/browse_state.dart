import 'package:movies/core/state/ui_state.dart';
import 'package:movies/features/home/data/models/movie_model.dart';

class BrowseState {
  final UiState<List<MovieModel>> moviesState;
  final String selectedGenre;

  const BrowseState({
    this.moviesState = const UiState.initial(),
    this.selectedGenre = 'Action',
  });
}
