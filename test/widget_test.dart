import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drivex/features/splash/splash_page.dart';

void main() {
  testWidgets('Splash page shows DriveX branding', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en')],
        home: const SplashPage(),
      ),
    );

    expect(find.text('DriveX'), findsOneWidget);

    // Let the 800ms timer fire. Because there is no GoRouter in this test,
    // the timer exits early and never calls AuthService/Supabase.
    await tester.pump(const Duration(seconds: 1));
  });
}