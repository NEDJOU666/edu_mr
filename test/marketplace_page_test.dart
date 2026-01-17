import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:edu_mr/marketplace_page.dart';

void main() {
  testWidgets('MarketplacePage shows loading spinner', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MarketplacePage()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
