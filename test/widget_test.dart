// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.


import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:edu_mr/main.dart';

import 'package:flutter/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Mock shared_preferences for tests
    const MethodChannel('plugins.flutter.io/shared_preferences')
        .setMockMethodCallHandler((MethodCall methodCall) async {
      if (methodCall.method == 'getAll') {
        return <String, Object?>{};
      }
      return null;
    });
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('Login page loads and shows Login button', (WidgetTester tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('fr')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        child: const EduMRApp(),
      ),
    );

    // Wait for localization to load
    await tester.pumpAndSettle();

    // Check for the presence of the localized 'Login' button
    expect(find.text('Login'), findsOneWidget);
    // Optionally, check for email/password fields
    expect(find.byType(TextField), findsNWidgets(2));
  });
}
