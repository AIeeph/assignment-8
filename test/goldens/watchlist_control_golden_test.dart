import 'package:flutter/material.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:streamy_app/widgets/watchlist_control.dart';

void main() {
  testGoldens('WatchlistControl golden', (tester) async {
    await loadAppFonts();

    await tester.pumpWidgetBuilder(
      Center(
        child: SizedBox(
          width: 520,
          child: WatchlistControl(onAdd: (_) {}),
        ),
      ),
      wrapper: materialAppWrapper(
        theme: ThemeData(useMaterial3: true),
      ),
      surfaceSize: const Size(600, 180),
    );

    await screenMatchesGolden(tester, 'watchlist_control');
  });
}
