import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/core/state/ui_state.dart';
import 'package:movies/features/home/data/repositories/home_repository.dart';
import 'package:movies/features/search/presentation/bloc/search_event.dart';
import 'package:movies/features/search/presentation/bloc/search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final HomeRepository _repository;
  int _request = 0;

  SearchBloc({HomeRepository? repository})
    : _repository = repository ?? HomeRepository(),
      super(const SearchState()) {
    on<SearchMoviesEvent>(_searchMovies);
  }

  Future<void> _searchMovies(
    SearchMoviesEvent event,
    Emitter<SearchState> emit,
  ) async {
    final request = ++_request;
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(state.copyWith(moviesState: const UiState.initial()));
      return;
    }

    emit(state.copyWith(moviesState: const UiState.loading()));

    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (request != _request || emit.isDone) return;
    try {
      final movies = await _repository.searchMovies(query: query);
      if (request != _request || emit.isDone) return;

      if (movies.isEmpty) {
        emit(state.copyWith(moviesState: const UiState.empty()));
        return;
      }

      emit(state.copyWith(moviesState: UiState.success(movies)));
    } catch (_) {
      if (request != _request || emit.isDone) return;
      emit(
        state.copyWith(
          moviesState: const UiState.error('Could not load results.'),
        ),
      );
    }
  }
}
