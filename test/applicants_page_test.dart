import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:edu_mr/applicants_page.dart';

void main() {
  testWidgets('ApplicantsPage shows loading spinner', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ApplicantsPage()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
