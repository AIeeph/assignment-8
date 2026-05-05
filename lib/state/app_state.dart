import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_reviews.dart';
import '../models/achievement.dart';
import '../models/movie.dart';
import '../models/review.dart';
import '../models/saved_movie.dart';
import '../models/search_history_entry.dart';
import '../models/streamy_relationship_snapshot.dart';
import '../models/streamy_user.dart';
import '../models/watch_event.dart';
import '../models/watch_plan.dart';
import '../services/streamy_cloud_sync_service.dart';
import '../services/streamy_local_store.dart';

class AppState extends ChangeNotifier {
  AppState({required SharedPreferences sharedPreferences})
      : _sharedPreferences = sharedPreferences,
        _localStore = StreamyLocalStore(sharedPreferences) {
    _restorePreferences();
    _publishRelationshipSnapshot();
  }

  static const _prefSelectedTabKey = 'selectedTabIndex';
  static const _prefSearchHistoryKey = 'searchHistory';
  static const _prefMoodKey = 'selectedMood';
  static const _prefThemeModeKey = 'themeMode';
  static const _prefFavouritesJsonKey = 'favouritesJson';
  static const _prefIsLoggedInKey = 'isLoggedIn';
  static const _prefUsernameKey = 'username';

  final SharedPreferences _sharedPreferences;
  final StreamyLocalStore _localStore;
  final StreamyCloudSyncService _cloudSyncService = StreamyCloudSyncService();

  ThemeMode _themeMode = ThemeMode.dark;
  bool _isLoggedIn = false;
  String _username = '';
  int _selectedTabIndex = 0;
  final List<String> _recentSearches = <String>[];
  final List<SearchHistoryEntry> _searchHistoryEntries = <SearchHistoryEntry>[];
  String? _savedMood;

  final Set<String> _watchlist = <String>{};
  final List<SavedMovie> _savedMovies = <SavedMovie>[];
  final Set<String> _watched = <String>{};
  final List<WatchEvent> _watchEvents = <WatchEvent>[];
  final Map<String, DateTime> _watchedAtByMovie = <String, DateTime>{};
  final Map<String, int> _watchedGenreCounts = <String, int>{};
  final Map<String, int> _watchPartySizes = <String, int>{};
  final List<WatchPlan> _plans = <WatchPlan>[];
  bool _hideWatched = false;
  String? _lastWatchedId;
  final Map<String, List<Review>> _reviews = {
    for (final entry in mockReviews.entries) entry.key: List<Review>.from(entry.value),
  };

  ThemeMode get themeMode => _themeMode;
  bool get isLoggedIn => _isLoggedIn;
  String get username => _username;
  int get selectedTabIndex => _selectedTabIndex;
  List<String> get recentSearches => List<String>.unmodifiable(_recentSearches);
  String? get savedMood => _savedMood;
  Stream<StreamyRelationshipSnapshot> get relationshipSnapshots => _cloudSyncService.snapshots;

  StreamyUser get currentUser => StreamyUser(
        id: _currentUserId,
        username: _username,
        themeMode: _themeMode.name,
        isLoggedIn: _isLoggedIn,
      );

  int get watchlistCount => _watchlist.length;
  int get watchedCount => _watched.length;
  int get watchedGenresCount => _watchedGenreCounts.values.where((count) => count > 0).length;
  int get currentStreakDays => _computeCurrentStreak();
  int get longestStreakDays => _computeLongestStreak();
  List<Achievement> get achievements => _buildAchievements();
  int get totalReviewsCount => _reviews.values.fold<int>(0, (sum, items) => sum + items.length);
  List<WatchPlan> get plans => List<WatchPlan>.unmodifiable(_plans);
  bool get hideWatched => _hideWatched;
  String? get lastWatchedId => _lastWatchedId;
  List<SavedMovie> get savedMovies => List<SavedMovie>.unmodifiable(_savedMovies);
  List<WatchEvent> get watchEvents => List<WatchEvent>.unmodifiable(_watchEvents);
  List<SearchHistoryEntry> get searchHistoryEntries => List<SearchHistoryEntry>.unmodifiable(_searchHistoryEntries);
  String get _currentUserId => _username.trim().isEmpty ? 'guest' : _username.trim().toLowerCase();

  void _restorePreferences() {
    _selectedTabIndex = _sharedPreferences.getInt(_prefSelectedTabKey) ?? 0;
    final history = _sharedPreferences.getStringList(_prefSearchHistoryKey) ?? <String>[];
    _recentSearches
      ..clear()
      ..addAll(history);
    _savedMood = _sharedPreferences.getString(_prefMoodKey);
    _isLoggedIn = _sharedPreferences.getBool(_prefIsLoggedInKey) ?? false;
    _username = _sharedPreferences.getString(_prefUsernameKey) ?? '';

    final savedTheme = _sharedPreferences.getString(_prefThemeModeKey);
    if (savedTheme == ThemeMode.light.name) {
      _themeMode = ThemeMode.light;
    } else if (savedTheme == ThemeMode.dark.name) {
      _themeMode = ThemeMode.dark;
    }

    _restoreFavouritesFromJson();
    _restoreRelationshipModels();
  }

  void setSelectedTabIndex(int index) {
    _selectedTabIndex = index;
    _sharedPreferences.setInt(_prefSelectedTabKey, index);
    notifyListeners();
  }

  void addRecentSearch(String query) {
    final normalized = query.trim();
    if (normalized.isEmpty) {
      return;
    }

    _recentSearches.remove(normalized);
    _recentSearches.insert(0, normalized);
    _searchHistoryEntries.removeWhere((entry) => entry.query == normalized);
    _searchHistoryEntries.insert(
      0,
      SearchHistoryEntry(
        userId: _currentUserId,
        query: normalized,
        createdAt: DateTime.now(),
      ),
    );

    if (_recentSearches.length > 8) {
      _recentSearches.removeRange(8, _recentSearches.length);
    }
    if (_searchHistoryEntries.length > 8) {
      _searchHistoryEntries.removeRange(8, _searchHistoryEntries.length);
    }

    _sharedPreferences.setStringList(_prefSearchHistoryKey, _recentSearches);
    _localStore.saveSearchHistory(_searchHistoryEntries);
    _publishRelationshipSnapshot();
    notifyListeners();
  }

  void setSavedMood(String? mood) {
    _savedMood = mood;
    if (mood == null) {
      _sharedPreferences.remove(_prefMoodKey);
    } else {
      _sharedPreferences.setString(_prefMoodKey, mood);
    }
    _publishRelationshipSnapshot();
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _sharedPreferences.setString(_prefThemeModeKey, _themeMode.name);
    _publishRelationshipSnapshot();
    notifyListeners();
  }

  bool login({required String username, required String password}) {
    final trimmed = username.trim();
    if (trimmed.isEmpty || password.trim().length < 4) {
      return false;
    }
    _username = trimmed;
    _isLoggedIn = true;
    _sharedPreferences.setBool(_prefIsLoggedInKey, true);
    _sharedPreferences.setString(_prefUsernameKey, _username);
    _publishRelationshipSnapshot();
    notifyListeners();
    return true;
  }

  void logout() {
    _isLoggedIn = false;
    _username = '';
    _sharedPreferences.setBool(_prefIsLoggedInKey, false);
    _sharedPreferences.remove(_prefUsernameKey);
    _publishRelationshipSnapshot();
    notifyListeners();
  }

  bool isInWatchlist(String movieId) {
    return _watchlist.contains(movieId);
  }

  bool isWatched(String movieId) {
    return _watched.contains(movieId);
  }

  int partySizeFor(String movieId) {
    return _watchPartySizes[movieId] ?? 1;
  }

  List<Movie> watchlistItems(List<Movie> allMovies) {
    return allMovies.where((movie) => _watchlist.contains(movie.id)).toList();
  }

  void addToWatchlist(Movie movie, {int partySize = 1}) {
    _watchlist.add(movie.id);
    _watchPartySizes[movie.id] = partySize;
    _savedMovies.removeWhere((item) => item.movieId == movie.id);
    _savedMovies.insert(
      0,
      SavedMovie(
        userId: _currentUserId,
        movieId: movie.id,
        addedAt: DateTime.now(),
        partySize: partySize,
      ),
    );
    _saveFavouritesToJson();
    _localStore.saveSavedMovies(_savedMovies);
    _publishRelationshipSnapshot();
    notifyListeners();
  }

  void removeFromWatchlist(Movie movie) {
    _watchlist.remove(movie.id);
    _watchPartySizes.remove(movie.id);
    _savedMovies.removeWhere((item) => item.movieId == movie.id);
    _saveFavouritesToJson();
    _localStore.saveSavedMovies(_savedMovies);
    _publishRelationshipSnapshot();
    notifyListeners();
  }

  void toggleWatchlist(Movie movie) {
    if (_watchlist.contains(movie.id)) {
      removeFromWatchlist(movie);
    } else {
      addToWatchlist(movie);
    }
  }

  void toggleWatched(Movie movie) {
    if (_watched.contains(movie.id)) {
      _watched.remove(movie.id);
      _watchedAtByMovie.remove(movie.id);
      _watchEvents.removeWhere((event) => event.movieId == movie.id);
      _decrementGenreCount(movie.genre);
      if (_lastWatchedId == movie.id) {
        _lastWatchedId = null;
      }
    } else {
      final watchedAt = DateTime.now();
      _watched.add(movie.id);
      _watchedAtByMovie[movie.id] = watchedAt;
      _watchEvents.removeWhere((event) => event.movieId == movie.id);
      _watchEvents.insert(
        0,
        WatchEvent(
          userId: _currentUserId,
          movieId: movie.id,
          watchedAt: watchedAt,
        ),
      );
      _incrementGenreCount(movie.genre);
      _lastWatchedId = movie.id;
    }
    _localStore.saveWatchEvents(_watchEvents);
    _publishRelationshipSnapshot();
    notifyListeners();
  }

  void toggleHideWatched() {
    _hideWatched = !_hideWatched;
    _publishRelationshipSnapshot();
    notifyListeners();
  }

  void clearWatchlist() {
    _watchlist.clear();
    _watchPartySizes.clear();
    _savedMovies.clear();
    _saveFavouritesToJson();
    _localStore.saveSavedMovies(_savedMovies);
    _publishRelationshipSnapshot();
    notifyListeners();
  }

  void submitPlan(WatchPlan plan) {
    _plans.insert(0, plan);
    clearWatchlist();
  }

  List<Review> reviewsFor(String movieId) {
    return List<Review>.unmodifiable(_reviews[movieId] ?? <Review>[]);
  }

  void addReview({
    required String movieId,
    required String comment,
    required int rating,
  }) {
    final author = _username.isEmpty ? 'Guest' : _username;
    final list = _reviews.putIfAbsent(movieId, () => <Review>[]);
    list.insert(
      0,
      Review(
        author: author,
        comment: comment.trim(),
        rating: rating,
        createdAt: DateTime.now(),
      ),
    );
    _publishRelationshipSnapshot();
    notifyListeners();
  }

  @override
  void dispose() {
    _cloudSyncService.dispose();
    super.dispose();
  }

  void _saveFavouritesToJson() {
    final payload = <String, dynamic>{
      'ids': _watchlist.toList(),
      'partySizes': _watchPartySizes,
    };
    _sharedPreferences.setString(_prefFavouritesJsonKey, jsonEncode(payload));
  }

  void _restoreFavouritesFromJson() {
    final raw = _sharedPreferences.getString(_prefFavouritesJsonKey);
    if (raw == null || raw.isEmpty) {
      return;
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final ids = (decoded['ids'] as List<dynamic>? ?? <dynamic>[]).map((e) => e.toString()).toList();
      final sizes = decoded['partySizes'] as Map<String, dynamic>? ?? <String, dynamic>{};

      _watchlist
        ..clear()
        ..addAll(ids);

      _watchPartySizes
        ..clear()
        ..addAll(
          sizes.map(
            (key, value) => MapEntry(key, value is int ? value : int.tryParse(value.toString()) ?? 1),
          ),
        );
    } catch (_) {
      _watchlist.clear();
      _watchPartySizes.clear();
    }
  }

  void _restoreRelationshipModels() {
    _savedMovies
      ..clear()
      ..addAll(_localStore.loadSavedMovies());
    _watchEvents
      ..clear()
      ..addAll(_localStore.loadWatchEvents());
    _searchHistoryEntries
      ..clear()
      ..addAll(_localStore.loadSearchHistory());

    // Chapter 15 swaps an in-memory repository for persistent storage.
    // These conversions keep older SharedPreferences data compatible.
    if (_savedMovies.isEmpty && _watchlist.isNotEmpty) {
      _savedMovies.addAll(
        _watchlist.map(
          (movieId) => SavedMovie(
            userId: _currentUserId,
            movieId: movieId,
            addedAt: DateTime.now(),
            partySize: _watchPartySizes[movieId] ?? 1,
          ),
        ),
      );
      _localStore.saveSavedMovies(_savedMovies);
    } else if (_savedMovies.isNotEmpty) {
      _watchlist
        ..clear()
        ..addAll(_savedMovies.map((item) => item.movieId));
      _watchPartySizes
        ..clear()
        ..addEntries(_savedMovies.map((item) => MapEntry(item.movieId, item.partySize)));
    }

    if (_watchEvents.isNotEmpty) {
      _watched
        ..clear()
        ..addAll(_watchEvents.map((event) => event.movieId));
      _watchedAtByMovie
        ..clear()
        ..addEntries(_watchEvents.map((event) => MapEntry(event.movieId, event.watchedAt)));
      _lastWatchedId = _watchEvents.first.movieId;
    }

    if (_searchHistoryEntries.isEmpty && _recentSearches.isNotEmpty) {
      _searchHistoryEntries.addAll(
        _recentSearches.map(
          (query) => SearchHistoryEntry(
            userId: _currentUserId,
            query: query,
            createdAt: DateTime.now(),
          ),
        ),
      );
      _localStore.saveSearchHistory(_searchHistoryEntries);
    } else if (_searchHistoryEntries.isNotEmpty) {
      _recentSearches
        ..clear()
        ..addAll(_searchHistoryEntries.map((entry) => entry.query));
    }
  }

  void _publishRelationshipSnapshot() {
    _cloudSyncService.publishSnapshot(
      StreamyRelationshipSnapshot(
        user: currentUser,
        savedMovies: List<SavedMovie>.unmodifiable(_savedMovies),
        watchEvents: List<WatchEvent>.unmodifiable(_watchEvents),
        searchHistory: List<SearchHistoryEntry>.unmodifiable(_searchHistoryEntries),
        reviewsByMovieId: {
          for (final entry in _reviews.entries) entry.key: List<Review>.unmodifiable(entry.value),
        },
      ),
    );
  }

  void _incrementGenreCount(String genre) {
    _watchedGenreCounts[genre] = (_watchedGenreCounts[genre] ?? 0) + 1;
  }

  void _decrementGenreCount(String genre) {
    final current = _watchedGenreCounts[genre] ?? 0;
    if (current <= 1) {
      _watchedGenreCounts.remove(genre);
    } else {
      _watchedGenreCounts[genre] = current - 1;
    }
  }

  int _computeCurrentStreak() {
    if (_watchedAtByMovie.isEmpty) {
      return 0;
    }

    final days = _watchedAtByMovie.values.map(_startOfDay).toSet();
    var cursor = _startOfDay(DateTime.now());
    var streak = 0;

    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int _computeLongestStreak() {
    if (_watchedAtByMovie.isEmpty) {
      return 0;
    }

    final sortedDays = _watchedAtByMovie.values.map(_startOfDay).toSet().toList()
      ..sort((a, b) => a.compareTo(b));

    var best = 1;
    var run = 1;
    for (var i = 1; i < sortedDays.length; i++) {
      final diff = sortedDays[i].difference(sortedDays[i - 1]).inDays;
      if (diff == 1) {
        run++;
        if (run > best) {
          best = run;
        }
      } else {
        run = 1;
      }
    }
    return best;
  }

  DateTime _startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  List<Achievement> _buildAchievements() {
    return [
      Achievement(
        title: 'First Watch',
        description: 'Watch your first title',
        progress: watchedCount,
        target: 1,
      ),
      Achievement(
        title: 'Movie Explorer',
        description: 'Watch 5 titles',
        progress: watchedCount,
        target: 5,
      ),
      Achievement(
        title: 'Genre Hopper',
        description: 'Watch 4 different genres',
        progress: watchedGenresCount,
        target: 4,
      ),
      Achievement(
        title: 'Streak Starter',
        description: '3-day watching streak',
        progress: currentStreakDays,
        target: 3,
      ),
      Achievement(
        title: 'Streak Master',
        description: '7-day longest streak',
        progress: longestStreakDays,
        target: 7,
      ),
    ];
  }
}
