import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/profile_detail_screen.dart';
import 'package:salary_scope/screens/profile_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/utils/market_benchmark.dart';

Widget _wrap(Widget home, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    darkTheme: AppTheme.dark,
    home: home,
  );
}

void _setViewSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _settleSnackbars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await _settleSnackbars(tester);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enterField(
  WidgetTester tester,
  Key fieldKey,
  String text,
) async {
  await _settleSnackbars(tester);
  final Finder editable = find.descendant(
    of: find.byKey(fieldKey),
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(editable);
  await tester.pumpAndSettle();
  await tester.enterText(editable, text);
  await tester.pumpAndSettle();
}

Future<void> _selectDropdown(
  WidgetTester tester,
  Key dropdownKey,
  String optionLabel,
) async {
  await _settleSnackbars(tester);
  final Finder dropdown = find.byKey(dropdownKey);
  await tester.ensureVisible(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(optionLabel).last);
  await tester.pumpAndSettle();
}

String _textAt(WidgetTester tester, Key key) {
  return tester.widget<Text>(find.byKey(key)).data!;
}

String _previewText(WidgetTester tester, Key key) {
  return tester
      .widget<Text>(
        find
            .descendant(
              of: find.byKey(key),
              matching: find.byType(Text),
            )
            .first,
      )
      .data!;
}

void main() {
  group('ProfileDetailScreen sections and session state', () {
    testWidgets('renders all four sections with default demo values',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const ProfileDetailScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Profile details'), findsOneWidget);
      for (final Key key in <Key>[
        const Key('profile-detail-fields-card'),
        const Key('profile-detail-professional-card'),
        const Key('profile-detail-preferences-card'),
        const Key('profile-detail-summary-card'),
      ]) {
        expect(find.byKey(key), findsOneWidget);
      }
      for (final String heading in <String>[
        'Editable demo fields',
        'Professional information',
        'Account preferences',
        'Profile summary',
      ]) {
        expect(find.text(heading), findsOneWidget);
      }

      expect(
          _textAt(tester, const Key('profile-detail-summary-name')), 'Arjun');
      expect(
        _textAt(tester, const Key('profile-detail-summary-email')),
        'demo@salaryscope.app',
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-initials')),
        'AR',
      );
      expect(
        _previewText(tester, const Key('profile-detail-median-preview')),
        contains(CurrencyFormatter.full(1650000, 'INR')),
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-professional')),
        contains(sampleFlutterRole.title),
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-preferences')),
        'Currency INR · Anonymous sharing Off · Pay alerts On',
      );
    });

    testWidgets('editable demonstration fields update the live summary',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const ProfileDetailScreen()));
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
      await _enterField(
        tester,
        const Key('profile-detail-headline-field'),
        'Building fair pay tools',
      );

      expect(
        _textAt(tester, const Key('profile-detail-summary-name')),
        'Priya Nair',
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-email')),
        'priya@example.com',
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-headline')),
        'Building fair pay tools',
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-initials')),
        'PN',
      );

      // Blank name uses a safe neutral fallback.
      await _enterField(
        tester,
        const Key('profile-detail-name-field'),
        '',
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-name')),
        'Demo member',
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-initials')),
        'DM',
      );
    });

    testWidgets('professional info and currency update the median preview',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const ProfileDetailScreen()));
      await tester.pumpAndSettle();

      await _selectDropdown(
        tester,
        const Key('profile-detail-role-dropdown'),
        sampleBackendRole.title,
      );
      await _selectDropdown(
        tester,
        const Key('profile-detail-city-dropdown'),
        sampleLondon.city,
      );
      await _selectDropdown(
        tester,
        const Key('profile-detail-experience-dropdown'),
        sampleSeniorExperience.displayName,
      );
      await _selectDropdown(
        tester,
        const Key('profile-detail-size-dropdown'),
        sampleEnterprise.label,
      );
      await _selectDropdown(
        tester,
        const Key('profile-detail-currency-dropdown'),
        'USD',
      );

      final SalaryRange native = MarketBenchmark.rangeFor(
        role: sampleBackendRole,
        location: sampleLondon,
        experience: sampleSeniorExperience,
        companySize: sampleEnterprise,
      );
      final double expected = MarketBenchmark.convert(
        native.median,
        native.currency,
        'USD',
      ).roundToDouble();

      expect(
        _previewText(tester, const Key('profile-detail-median-preview')),
        contains(CurrencyFormatter.full(expected, 'USD')),
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-professional')),
        allOf([
          contains(sampleBackendRole.title),
          contains('London'),
          contains(sampleSeniorExperience.displayName),
          contains(sampleEnterprise.label),
        ]),
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-preferences')),
        contains('Currency USD'),
      );
    });

    testWidgets('preference toggles update summary and Reset restores defaults',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const ProfileDetailScreen()));
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('profile-detail-sharing-switch')),
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('profile-detail-alerts-switch')),
      );
      await _enterField(
        tester,
        const Key('profile-detail-name-field'),
        'Taylor Reed',
      );

      expect(
        _textAt(tester, const Key('profile-detail-summary-preferences')),
        'Currency INR · Anonymous sharing On · Pay alerts Off',
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-name')),
        'Taylor Reed',
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('profile-detail-reset-button')),
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-name')),
        'Arjun',
      );
      expect(
        _textAt(tester, const Key('profile-detail-summary-preferences')),
        'Currency INR · Anonymous sharing Off · Pay alerts On',
      );
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('profile-detail-sharing-switch')),
            )
            .value,
        isFalse,
      );
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('profile-detail-alerts-switch')),
            )
            .value,
        isTrue,
      );
    });

    testWidgets('Save to demo session emits the current snapshot',
        (WidgetTester tester) async {
      ProfileSessionSnapshot? saved;
      await tester.pumpWidget(
        _wrap(ProfileDetailScreen(
          onSave: (ProfileSessionSnapshot snapshot) => saved = snapshot,
        )),
      );
      await tester.pumpAndSettle();

      await _enterField(
        tester,
        const Key('profile-detail-name-field'),
        'Morgan Lee',
      );
      await _enterField(
        tester,
        const Key('profile-detail-email-field'),
        'morgan@example.com',
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('profile-detail-sharing-switch')),
      );
      await _selectDropdown(
        tester,
        const Key('profile-detail-currency-dropdown'),
        'GBP',
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('profile-detail-save-button')),
      );

      expect(saved, isNotNull);
      expect(saved!.displayName, 'Morgan Lee');
      expect(saved!.email, 'morgan@example.com');
      expect(saved!.anonymousSharing, isTrue);
      expect(saved!.payAlerts, isTrue);
      expect(saved!.preferredCurrency, 'GBP');
    });

    testWidgets('embedded renders only the scrollable body',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(const Scaffold(
          body: ProfileDetailScreen(embedded: true),
        )),
      );
      await tester.pumpAndSettle();

      expect(find.text('Profile details'), findsNothing);
      expect(
        find.byKey(const Key('profile-detail-summary-card')),
        findsOneWidget,
      );
    });
  });

  group('ProfileDetailScreen entry point', () {
    testWidgets('ProfileScreen pushes the editor and syncs saved values back',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const Scaffold(body: ProfileScreen())));
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.byKey(const Key('profile-detail-button')));
      expect(find.byType(ProfileDetailScreen), findsOneWidget);
      expect(
        _textAt(tester, const Key('profile-detail-summary-name')),
        'Arjun',
      );

      await _enterField(
        tester,
        const Key('profile-detail-name-field'),
        'Priya Nair',
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('profile-detail-save-button')),
      );
      await _settleSnackbars(tester);

      Navigator.of(tester.element(find.byType(ProfileDetailScreen))).pop();
      await tester.pumpAndSettle();

      expect(find.byType(ProfileDetailScreen), findsNothing);
      expect(
        _textAt(tester, const Key('profile-name-text')),
        'Priya Nair',
      );
    });

    testWidgets('onOpenProfileDetail override is invoked',
        (WidgetTester tester) async {
      bool opened = false;
      await tester.pumpWidget(
        _wrap(Scaffold(
          body: ProfileScreen(
            onOpenProfileDetail: () => opened = true,
          ),
        )),
      );
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.byKey(const Key('profile-detail-button')));
      expect(opened, isTrue);
      expect(find.byType(ProfileDetailScreen), findsNothing);
    });
  });

  group('ProfileDetailScreen overflow and theming sweeps', () {
    testWidgets('zero overflow across phones, landscape, tablet and desktop',
        (WidgetTester tester) async {
      for (final ThemeData theme in <ThemeData>[
        AppTheme.light,
        AppTheme.dark,
      ]) {
        for (final Size size in <Size>[
          const Size(320, 568),
          const Size(360, 800),
          const Size(800, 360),
          const Size(768, 1024),
          const Size(1440, 900),
        ]) {
          _setViewSize(tester, size);
          await tester.pumpWidget(
            _wrap(const ProfileDetailScreen(), theme: theme),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}
