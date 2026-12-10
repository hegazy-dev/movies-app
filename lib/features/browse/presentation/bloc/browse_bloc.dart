import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/core/state/ui_state.dart';
import 'package:movies/features/browse/presentation/bloc/browse_event.dart';
import 'package:movies/features/browse/presentation/bloc/browse_state.dart';
import 'package:movies/features/home/data/repositories/home_repository.dart';

class BrowseBloc extends Bloc<BrowseEvent, BrowseState> {
  final HomeRepository _repository;
  int _request = 0;

  BrowseBloc({HomeRepository? repository})
    : _repository = repository ?? HomeRepository(),
      super(const BrowseState()) {
    on<GetBrowseMoviesEvent>(_getBrowseMovies);
  }

  Future<void> _getBrowseMovies(
    GetBrowseMoviesEvent event,
    Emitter<BrowseState> emit,
  ) async {
    final request = ++_request;
    emit(
      BrowseState(
        moviesState: const UiState.loading(),
        selectedGenre: event.genre,
      ),
    );

    try {
      final movies = await _repository.getMovies(genre: event.genre);
      if (request != _request || emit.isDone) return;
      emit(
        BrowseState(
          moviesState: movies.isEmpty
              ? const UiState.empty()
              : UiState.success(movies),
          selectedGenre: event.genre,
        ),
      );
    } catch (_) {
      if (request != _request || emit.isDone) return;
      emit(
        BrowseState(
          moviesState: const UiState.error('Could not load movies.'),
          selectedGenre: event.genre,
        ),
      );
    }
  }
}
