import 'review.dart';
import 'saved_movie.dart';
import 'search_history_entry.dart';
import 'streamy_user.dart';
import 'watch_event.dart';

class StreamyRelationshipSnapshot {
  const StreamyRelationshipSnapshot({
    required this.user,
    required this.savedMovies,
    required this.watchEvents,
    required this.searchHistory,
    required this.reviewsByMovieId,
  });

  final StreamyUser user;
  final List<SavedMovie> savedMovies;
  final List<WatchEvent> watchEvents;
  final List<SearchHistoryEntry> searchHistory;
  final Map<String, List<Review>> reviewsByMovieId;
}
