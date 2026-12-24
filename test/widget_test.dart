import 'package:flutter_test/flutter_test.dart';
import 'package:drivex/main.dart';

void main() {
  testWidgets('DriveX app renders splash then home', (WidgetTester tester) async {
    await tester.pumpWidget(const DriveXApp());
    expect(find.text('DriveX'), findsOneWidget);

    // Let the splash timer finish
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
  });
}