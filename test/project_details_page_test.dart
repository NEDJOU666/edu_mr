import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:edu_mr/project_details_page.dart';

void main() {
  testWidgets('ProjectDetailsPage shows loading spinner', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProjectDetailsPage()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('ProjectDetailsPage shows error message', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProjectDetailsPage()));
    // Simulate error state
    final state = tester.state(find.byType(ProjectDetailsPage)) as dynamic;
    state.setState(() { state.loading = false; state.error = 'Test error'; });
    await tester.pump();
    expect(find.text('Test error'), findsOneWidget);
  });
}
