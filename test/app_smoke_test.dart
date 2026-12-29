import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/main.dart';
import 'package:salary_scope/screens/onboarding_screen.dart';
import 'package:salary_scope/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('SalaryScopeApp shows splash then onboarding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SalaryScopeApp());
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Salary Scope'), findsOneWidget);

    // Advance past the default splash duration and cross-fade transition.
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Know your worth before you negotiate'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
