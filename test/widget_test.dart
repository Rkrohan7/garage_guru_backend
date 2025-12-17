import 'package:flutter_test/flutter_test.dart';
import 'package:garage_guru/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GarageGuruApp());

    // Verify that our app shows the splash screen initially
    expect(find.text('Garage Guru'), findsOneWidget);
  });
}
