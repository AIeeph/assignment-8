import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streamy_app/data/movie_repository.dart';
import 'package:streamy_app/models/movie.dart';
import 'package:streamy_app/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Chapter 17 Unit Tests - MovieRepository', () {
    final repository = MovieRepository();

    test('fetchTrendingMovies returns only trending titles', () async {
      final trending = await repository.fetchTrendingMovies();

      expect(trending, isNotEmpty);
      expect(trending.every((movie) => movie.isTrending), isTrue);
    });

    test('getMovieById returns a movie for known id', () {
      final movie = repository.getMovieById('1');

      expect(movie, isNotNull);
      expect(movie!.title, 'The Dark Knight');
    });

    test('getSimilarMovies does not include the source movie', () {
      final source = repository.getMovieById('1')!;
      final similar = repository.getSimilarMovies(source);

      expect(similar.any((movie) => movie.id == source.id), isFalse);
      expect(similar.every((movie) => movie.genre == source.genre), isTrue);
    });

    test('Movie JSON serialization roundtrip preserves id and title', () {
      const movie = Movie(
        id: '42',
        title: 'Test Title',
        imageUrl: 'https://example.com/poster.jpg',
        genre: 'Drama',
        rating: 8.2,
        duration: '1h 50m',
        description: 'Sample',
        platform: 'Netflix',
        isSeries: false,
        isTrending: true,
      );

      final decoded = Movie.fromJson(movie.toJson());

      expect(decoded.id, movie.id);
      expect(decoded.title, movie.title);
      expect(decoded.isSeries, movie.isSeries);
    });
  });

  group('Chapter 17 Unit Tests - AppState', () {
    late SharedPreferences prefs;
    late AppState state;
    final repository = MovieRepository();

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      prefs = await SharedPreferences.getInstance();
      state = AppState(sharedPreferences: prefs);
    });

    tearDown(() {
      state.dispose();
    });

    test('login succeeds with valid credentials', () {
      final ok = state.login(username: 'alex', password: '1234');

      expect(ok, isTrue);
      expect(state.isLoggedIn, isTrue);
      expect(state.username, 'alex');
    });

    test('watchlist toggles item and persists json payload', () {
      final movie = repository.getMovieById('1')!;

      state.addToWatchlist(movie, partySize: 3);
      expect(state.isInWatchlist(movie.id), isTrue);

      final raw = prefs.getString('favouritesJson');
      expect(raw, isNotNull);
      expect(raw, contains(movie.id));

      state.removeFromWatchlist(movie);
      expect(state.isInWatchlist(movie.id), isFalse);
    });

    test('toggleTheme switches between light and dark', () {
      final initial = state.themeMode;
      state.toggleTheme();

      expect(state.themeMode, isNot(initial));
      expect(
        prefs.getString('themeMode'),
        anyOf(ThemeMode.light.name, ThemeMode.dark.name),
      );
    });
  });
}
