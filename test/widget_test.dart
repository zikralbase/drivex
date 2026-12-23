import 'package:flutter_test/flutter_test.dart';
import 'package:drivex/main.dart';

void main() {
  testWidgets('DriveX app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DriveXApp());
    expect(find.text('DriveX 🚗 Design System'), findsOneWidget);
  });
}