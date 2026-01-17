import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:edu_mr/workspace_page.dart';

void main() {
  testWidgets('WorkspacePage shows loading spinner', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WorkspacePage()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
