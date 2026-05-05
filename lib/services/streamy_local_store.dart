import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_movie.dart';
import '../models/search_history_entry.dart';
import '../models/watch_event.dart';

class StreamyLocalStore {
  const StreamyLocalStore(this._prefs);

  static const savedMoviesKey = 'savedMovieRelationships';
  static const watchEventsKey = 'watchEventRelationships';
  static const searchHistoryKey = 'searchHistoryRelationships';

  final SharedPreferences _prefs;

  List<SavedMovie> loadSavedMovies() {
    return _decodeList(
      key: savedMoviesKey,
      parser: SavedMovie.fromJson,
    );
  }

  Future<void> saveSavedMovies(List<SavedMovie> items) {
    return _saveList(savedMoviesKey, items.map((item) => item.toJson()).toList());
  }

  List<WatchEvent> loadWatchEvents() {
    return _decodeList(
      key: watchEventsKey,
      parser: WatchEvent.fromJson,
    );
  }

  Future<void> saveWatchEvents(List<WatchEvent> items) {
    return _saveList(watchEventsKey, items.map((item) => item.toJson()).toList());
  }

  List<SearchHistoryEntry> loadSearchHistory() {
    return _decodeList(
      key: searchHistoryKey,
      parser: SearchHistoryEntry.fromJson,
    );
  }

  Future<void> saveSearchHistory(List<SearchHistoryEntry> items) {
    return _saveList(searchHistoryKey, items.map((item) => item.toJson()).toList());
  }

  List<T> _decodeList<T>({
    required String key,
    required T Function(Map<String, dynamic>) parser,
  }) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return <T>[];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => parser(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> items) {
    return _prefs.setString(key, jsonEncode(items));
  }
}
