import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quickseat/main.dart';

void main() {
  testWidgets('App starts and shows booking screen', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(ProviderScope(child: QuickSeatApp()));

    // Verify that the title is present
    expect(find.text('New Reservation'), findsOneWidget);
  });
}
