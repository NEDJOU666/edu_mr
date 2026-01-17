import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:edu_mr/review_page.dart';

void main() {
  testWidgets('ReviewPage shows loading spinner', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ReviewPage()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
