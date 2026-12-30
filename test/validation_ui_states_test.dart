import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/screens/dashboard_screen.dart';
import 'package:salary_scope/screens/profile_detail_screen.dart';
import 'package:salary_scope/theme/theme.dart';

Widget _wrap(Widget home) {
  return MaterialApp(theme: AppTheme.light, home: home);
}

Finder _editableIn(Key key) {
  return find.descendant(
    of: find.byKey(key),
    matching: find.byType(EditableText),
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

Future<void> _enterField(
  WidgetTester tester,
  Key fieldKey,
  String text,
) async {
  final Finder editable = _editableIn(fieldKey);
  await tester.ensureVisible(editable);
  await tester.pumpAndSettle();
  await tester.enterText(editable, text);
  await tester.pumpAndSettle();
}

Future<void> _selectFilterOption(
  WidgetTester tester,
  Key outerKey,
  String optionLabel,
) async {
  await tester.ensureVisible(find.byKey(outerKey));
  await tester.pump();
  await tester.tap(find.byKey(outerKey));
  await tester.pumpAndSettle();
  await tester.tap(find.text(optionLabel).last);
  await tester.pumpAndSettle();
}

void main() {
  group('ProfileDetailScreen editable field validation', () {
    testWidgets(
      'blocks save when the display name or email is invalid',
      (WidgetTester tester) async {
        var saved = false;
        await tester.pumpWidget(
          _wrap(
            ProfileDetailScreen(
              onSave: (_) => saved = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await _enterField(
          tester,
          const Key('profile-detail-name-field'),
          'A',
        );
        await _enterField(
          tester,
          const Key('profile-detail-email-field'),
          'not-an-email',
        );

        expect(find.text('Name must be at least 2 characters'), findsOneWidget);
        expect(find.text('Enter a valid email address'), findsOneWidget);

        await _tapVisible(
          tester,
          find.byKey(const Key('profile-detail-save-button')),
        );
        await tester.pumpAndSettle();

        expect(saved, isFalse);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'saves the snapshot when the editable fields are valid',
      (WidgetTester tester) async {
        ProfileSessionSnapshot? saved;
        await tester.pumpWidget(
          _wrap(
            ProfileDetailScreen(
              onSave: (ProfileSessionSnapshot snapshot) => saved = snapshot,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await _enterField(
          tester,
          const Key('profile-detail-name-field'),
          'Priya Nair',
        );
        await _enterField(
          tester,
          const Key('profile-detail-email-field'),
          'priya@example.com',
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('profile-detail-save-button')),
        );
        await tester.pumpAndSettle();

        expect(saved, isNotNull);
        expect(saved!.displayName, 'Priya Nair');
        expect(saved!.email, 'priya@example.com');
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('DashboardScreen recent activity empty state', () {
    testWidgets(
      'shows the empty state when role and city filters exclude all entries',
      (WidgetTester tester) async {
        await tester.pumpWidget(_wrap(const DashboardScreen()));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('dashboard-activity-item-entry-001')),
            findsOneWidget);

        await _selectFilterOption(
          tester,
          const Key('dashboard-role-dropdown'),
          'Flutter Developer',
        );
        await _selectFilterOption(
          tester,
          const Key('dashboard-city-dropdown'),
          'Remote',
        );
        await tester.pumpAndSettle();

        expect(
            find.byKey(const Key('dashboard-activity-empty')), findsOneWidget);
        expect(
          find.byKey(const Key('dashboard-activity-item-entry-001')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('dashboard-activity-item-entry-002')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
