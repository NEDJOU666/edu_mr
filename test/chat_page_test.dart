import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:edu_mr/chat_page.dart';

void main() {
  testWidgets('ChatPage shows loading spinner', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ChatPage()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
