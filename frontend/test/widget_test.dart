import 'package:flutter_test/flutter_test.dart';
import 'package:are_you_here/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AreYouHereApp());
    expect(find.text('AreYouHere'), findsOneWidget);
  });
}
