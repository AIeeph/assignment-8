import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streamy_app/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('UI test: app opens login screen', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(StreamyApp(sharedPreferences: prefs));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Streamy'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
