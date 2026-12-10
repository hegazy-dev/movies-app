abstract class BrowseEvent {}

class GetBrowseMoviesEvent extends BrowseEvent {
  final String genre;

  GetBrowseMoviesEvent(this.genre);
}
