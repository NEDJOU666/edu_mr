import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:edu_mr/profile_page.dart';

void main() {
  testWidgets('ProfilePage shows loading spinner', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
