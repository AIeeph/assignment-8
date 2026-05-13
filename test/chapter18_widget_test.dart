import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamy_app/models/movie.dart';
import 'package:streamy_app/widgets/movie_card.dart';
import 'package:streamy_app/widgets/watchlist_control.dart';

void main() {
  testWidgets('Chapter 18 Widget Test - MovieCard renders movie data', (tester) async {
    const movie = Movie(
      id: 'm-1',
      title: 'Widget Test Movie',
      imageUrl: 'https://example.com/poster.jpg',
      genre: 'Action',
      rating: 8.9,
      duration: '2h 10m',
      description: 'A test description',
      platform: 'Netflix',
      isSeries: false,
      isTrending: true,
    );

    var tapped = false;

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox.shrink(),
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MovieCard(
            movie: movie,
            onTap: () {
              tapped = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('Widget Test Movie'), findsOneWidget);
    expect(find.text('A test description'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('2h 10m'), findsOneWidget);

    await tester.tap(find.byType(MovieCard));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('Chapter 18 Widget Test - WatchlistControl updates group size and emits selected value', (tester) async {
    int selectedPartySize = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WatchlistControl(
            onAdd: (size) {
              selectedPartySize = size;
            },
          ),
        ),
      ),
    );

    expect(find.text('Group: 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase group size'));
    await tester.tap(find.byTooltip('Increase group size'));
    await tester.pump();

    expect(find.text('Group: 3'), findsOneWidget);

    await tester.tap(find.text('Add to Watchlist'));
    await tester.pump();

    expect(selectedPartySize, 3);
  });
}
