import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('SalaryScopeApp renders entry point placeholder', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SalaryScopeApp());
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Salary Scope'), findsOneWidget);
  });
}
