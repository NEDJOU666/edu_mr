import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:edu_mr/wallet_page.dart';

void main() {
  testWidgets('WalletPage shows loading spinner', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WalletPage()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
