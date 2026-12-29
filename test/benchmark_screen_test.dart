import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/benchmark_screen.dart';
import 'package:salary_scope/screens/main_navigation_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/benchmark_form_validators.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/utils/market_benchmark.dart';

Widget _wrap(Widget home, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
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

Future<void> _enterSalary(WidgetTester tester, String text) async {
  await _settleSnackbars(tester);
  final Finder fieldFinder = find.byKey(const Key('benchmark-salary-field'));
  await tester.ensureVisible(fieldFinder);
  await tester.pumpAndSettle();
  final Finder editable = find.descendant(
    of: fieldFinder,
    matching: find.byType(EditableText),
  );
  await tester.enterText(editable, text);
  await tester.pumpAndSettle();
}

String _salaryText(WidgetTester tester) {
  return tester
      .widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('benchmark-salary-field')),
          matching: find.byType(TextField),
        ),
      )
      .controller!
      .text;
}

Future<void> _selectDropdown(
  WidgetTester tester,
  Key dropdownKey,
  String optionLabel,
) async {
  final Finder dropdown = find.byKey(dropdownKey);
  await tester.ensureVisible(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(optionLabel).last);
  await tester.pumpAndSettle();
}

void main() {
  group('BenchmarkFormValidators (pure unit rules)', () {
    test('dropdown validators reject null or empty selections', () {
      expect(BenchmarkFormValidators.jobRole(null), isNotNull);
      expect(BenchmarkFormValidators.jobRole(''), isNotNull);
      expect(BenchmarkFormValidators.jobRole('   '), isNotNull);
      expect(BenchmarkFormValidators.jobRole('role-flutter'), isNull);

      expect(BenchmarkFormValidators.city(null), isNotNull);
      expect(BenchmarkFormValidators.city(''), isNotNull);
      expect(BenchmarkFormValidators.city('loc-bengaluru'), isNull);

      expect(BenchmarkFormValidators.companySize(null), isNotNull);
      expect(BenchmarkFormValidators.companySize(''), isNotNull);
      expect(BenchmarkFormValidators.companySize('size-large'), isNull);

      expect(BenchmarkFormValidators.experience(null), isNotNull);
      expect(BenchmarkFormValidators.experience(-1), isNotNull);
      expect(BenchmarkFormValidators.experience(0), isNull);
      expect(BenchmarkFormValidators.experience(6), isNull);
    });

    test('current salary enforces required, numeric, positive and upper bound',
        () {
      expect(
        BenchmarkFormValidators.currentSalary(null),
        BenchmarkFormValidators.salaryRequiredMessage,
      );
      expect(
        BenchmarkFormValidators.currentSalary(''),
        BenchmarkFormValidators.salaryRequiredMessage,
      );
      expect(
        BenchmarkFormValidators.currentSalary('   '),
        BenchmarkFormValidators.salaryRequiredMessage,
      );

      for (final String bad in <String>[
        'abc',
        '12abc',
        'NaN',
        'Infinity',
        '-Infinity',
        '--5',
      ]) {
        expect(
          BenchmarkFormValidators.currentSalary(bad),
          BenchmarkFormValidators.salaryInvalidMessage,
          reason: 'input "$bad" must be rejected as non-numeric',
        );
      }

      for (final String nonPositive in <String>[
        '0',
        '0.0',
        '00',
        '-1',
        '-85000'
      ]) {
        expect(
          BenchmarkFormValidators.currentSalary(nonPositive),
          BenchmarkFormValidators.salaryNotPositiveMessage,
        );
      }

      expect(
        BenchmarkFormValidators.currentSalary('1000000000'),
        BenchmarkFormValidators.salaryTooLargeMessage,
      );
      expect(
        BenchmarkFormValidators.currentSalary('2500000000'),
        BenchmarkFormValidators.salaryTooLargeMessage,
      );

      for (final String ok in <String>[
        '1',
        '1520000',
        '16,50,000',
        ' 2400000 ',
        '45000.50',
      ]) {
        expect(
          BenchmarkFormValidators.currentSalary(ok),
          isNull,
          reason: 'input "$ok" must be valid',
        );
        expect(BenchmarkFormValidators.isValidSalary(ok), isTrue);
      }
    });

    test('parseSalary strips commas and rejects non-finite values', () {
      expect(BenchmarkFormValidators.parseSalary('16,50,000'), 1650000);
      expect(BenchmarkFormValidators.parseSalary(' 1,520,000 '), 1520000);
      expect(BenchmarkFormValidators.parseSalary(''), isNull);
      expect(BenchmarkFormValidators.parseSalary(null), isNull);
      expect(BenchmarkFormValidators.parseSalary('abc'), isNull);
      expect(BenchmarkFormValidators.parseSalary('Infinity'), isNull);
      expect(BenchmarkFormValidators.parseSalary('NaN'), isNull);
    });
  });

  group('BenchmarkScreen form structure and sample data', () {
    testWidgets(
        'renders a single Form with all five required fields and presets',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Form), findsOneWidget);
      final Form form = tester.widget<Form>(find.byType(Form));
      expect(form.autovalidateMode, AutovalidateMode.onUserInteraction);

      expect(find.text('Job role'), findsOneWidget);
      expect(find.text('City'), findsOneWidget);
      expect(find.text('Experience'), findsOneWidget);
      expect(find.text('Company size'), findsOneWidget);
      expect(find.text('Current annual salary'), findsOneWidget);

      expect(
        find.byKey(const Key('benchmark-role-dropdown')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('benchmark-location-dropdown')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('benchmark-experience-dropdown')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('benchmark-size-dropdown')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('benchmark-salary-field')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('benchmark-submit-button')),
        findsOneWidget,
      );

      // Salary field is pre-filled with valid sample data out of the box.
      expect(_salaryText(tester), '1650000');

      // Bundled sampleSalaryEntries are surfaced as sample presets.
      expect(find.text('Sample data presets'), findsOneWidget);
      for (final SalaryEntry entry in sampleSalaryEntries) {
        expect(
          find.byKey(Key('benchmark-preset-${entry.id}')),
          findsOneWidget,
        );
        expect(
          find.text(
            CurrencyFormatter.full(entry.baseSalary, entry.currency),
          ),
          findsNothing, // Rendered with label prefix, checked below instead.
        );
      }
      expect(
        find.textContaining(
          CurrencyFormatter.full(
            sampleFlutterEntry.baseSalary,
            sampleFlutterEntry.currency,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          CurrencyFormatter.full(
            sampleBackendEntry.baseSalary,
            sampleBackendEntry.currency,
          ),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Run benchmark validates all five field messages on bad input',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      final List<BenchmarkResult> submitted = <BenchmarkResult>[];
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: BenchmarkScreen(
              onBenchmarkSubmitted: submitted.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> expectSubmitError(String salary, String message) async {
        await _enterSalary(tester, salary);
        await _tapVisible(
          tester,
          find.byKey(const Key('benchmark-submit-button')),
        );
        expect(find.text(message), findsOneWidget, reason: 'salary "$salary"');
        expect(submitted, isEmpty);
        expect(tester.takeException(), isNull);
      }

      await expectSubmitError(
        '',
        BenchmarkFormValidators.salaryRequiredMessage,
      );
      await expectSubmitError(
        '   ',
        BenchmarkFormValidators.salaryRequiredMessage,
      );
      await expectSubmitError(
        'abc',
        BenchmarkFormValidators.salaryInvalidMessage,
      );
      await expectSubmitError(
        '0',
        BenchmarkFormValidators.salaryNotPositiveMessage,
      );
      await expectSubmitError(
        '-50000',
        BenchmarkFormValidators.salaryNotPositiveMessage,
      );
      await expectSubmitError(
        '1000000000',
        BenchmarkFormValidators.salaryTooLargeMessage,
      );

      // Valid submission runs and notifies listener with a fresh result.
      await _enterSalary(tester, '2,600,000');
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-submit-button')),
      );

      expect(
        find.text(BenchmarkFormValidators.salaryRequiredMessage),
        findsNothing,
      );
      expect(
        find.text(BenchmarkFormValidators.salaryInvalidMessage),
        findsNothing,
      );
      expect(
        find.text(BenchmarkFormValidators.salaryNotPositiveMessage),
        findsNothing,
      );
      expect(
        find.text(BenchmarkFormValidators.salaryTooLargeMessage),
        findsNothing,
      );
      expect(submitted, hasLength(1));
      expect(submitted.single.entry.baseSalary, 2600000);
      expect(submitted.single.entry.currency, 'INR');
      expect(submitted.single.entry.role.id, sampleFlutterRole.id);
      expect(submitted.single.entry.location.id, sampleBengaluru.id);
      expect(submitted.single.position, BenchmarkPosition.aboveMarket);
      expect(find.textContaining('Last run: Above market'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('autovalidates salary on user interaction without submit',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      await _enterSalary(tester, 'xyz');
      expect(
        find.text(BenchmarkFormValidators.salaryInvalidMessage),
        findsOneWidget,
      );
      // Live preview retains last valid pay (no crash or zeroing).
      expect(find.text('Estimated market median'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _enterSalary(tester, '2000000');
      expect(
        find.text(BenchmarkFormValidators.salaryInvalidMessage),
        findsNothing,
      );
      expect(find.text('Above market'), findsWidgets);
    });
  });

  group('BenchmarkScreen presets, reset and integrations', () {
    testWidgets(
        'sample presets fill all five fields and reset restores defaults',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      // Apply backend Remote sample.
      await _tapVisible(
        tester,
        find.byKey(
          Key('benchmark-preset-${sampleBackendEntry.id}'),
        ),
      );

      expect(_salaryText(tester), '160000');
      expect(
        find.descendant(
          of: find.byKey(const Key('benchmark-role-dropdown')),
          matching: find.text(sampleBackendRole.title),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('benchmark-location-dropdown')),
          matching: find.text(sampleRemoteGlobal.city),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('benchmark-experience-dropdown')),
          matching: find.text(sampleSeniorExperience.displayName),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('benchmark-size-dropdown')),
          matching: find.text(sampleEnterprise.label),
        ),
        findsWidgets,
      );
      // 160k USD base against remote senior enterprise median is below market.
      expect(find.text('Below market'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Apply Flutter Bengaluru sample.
      await _tapVisible(
        tester,
        find.byKey(Key('benchmark-preset-${sampleFlutterEntry.id}')),
      );
      expect(_salaryText(tester), '1520000');
      expect(find.text('Competitive'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Reset form restores initial defaults and clears any error.
      await _enterSalary(tester, '');
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-submit-button')),
      );
      expect(
        find.text(BenchmarkFormValidators.salaryRequiredMessage),
        findsOneWidget,
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-reset-button')),
      );
      expect(
        find.text(BenchmarkFormValidators.salaryRequiredMessage),
        findsNothing,
      );
      expect(_salaryText(tester), '1650000');
      expect(
        find.descendant(
          of: find.byKey(const Key('benchmark-role-dropdown')),
          matching: find.text(sampleFlutterRole.title),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('benchmark-size-dropdown')),
          matching: find.text(sampleLarge.label),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'city change converts valid salary with offline FX and never mixes currencies',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      // INR -> GBP conversion for 1,650,000 INR.
      await _selectDropdown(
        tester,
        const Key('benchmark-location-dropdown'),
        sampleLondon.city,
      );
      final double expectedGbp = MarketBenchmark.convert(1650000, 'INR', 'GBP');
      expect(_salaryText(tester), expectedGbp.round().toString());
      final double londonMedian = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleLondon,
      ).median;
      expect(
        find.text(CurrencyFormatter.full(londonMedian, 'GBP')),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);

      // GBP -> USD conversion for the converted salary.
      await _selectDropdown(
        tester,
        const Key('benchmark-location-dropdown'),
        sampleRemoteGlobal.city,
      );
      final double expectedUsd =
          MarketBenchmark.convert(expectedGbp, 'GBP', 'USD');
      expect(_salaryText(tester), expectedUsd.round().toString());
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Save snapshot and Compare offers block invalid salary and work when valid',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      int compareCalls = 0;
      final List<BenchmarkResult> saved = <BenchmarkResult>[];
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: BenchmarkScreen(
              onOpenCompare: () => compareCalls++,
              onSavedBenchmark: saved.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Block when salary is invalid.
      await _enterSalary(tester, '0');
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-save-button')),
      );
      expect(saved, isEmpty);
      expect(find.text('Save snapshot'), findsOneWidget);
      expect(
        find.text('Enter a valid current salary before saving.'),
        findsOneWidget,
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-compare-cta')),
      );
      expect(compareCalls, 0);
      expect(
        find.text('Enter a valid current salary before comparing offers.'),
        findsOneWidget,
      );

      // Works once valid.
      await _enterSalary(tester, '1700000');
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-save-button')),
      );
      expect(saved, hasLength(1));
      expect(saved.single.range.median, sampleInrRange.median);
      expect(find.text('Saved (1)'), findsOneWidget);
      expect(
        find.text('Benchmark snapshot saved locally (demo only).'),
        findsOneWidget,
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-compare-cta')),
      );
      expect(compareCalls, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('works inside MainNavigationScreen Benchmark tab',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const MainNavigationScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Benchmark').first);
      await tester.pumpAndSettle();

      expect(find.byType(BenchmarkScreen), findsOneWidget);
      expect(find.byType(Form), findsOneWidget);
      await _enterSalary(tester, '999999');
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-submit-button')),
      );
      expect(find.textContaining('Last run: Below market'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('BenchmarkScreen theming and responsiveness', () {
    testWidgets('hero text colors stay legible in dark theme on AppCard.hero',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(
          const Scaffold(body: BenchmarkScreen()),
          theme: AppTheme.dark,
        ),
      );
      await tester.pumpAndSettle();

      final Text medianText = tester.widget<Text>(
        find.byKey(const Key('benchmark-median-amount')),
      );
      expect(medianText.style?.color, AppColors.white);
      expect(find.text('Below market'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'zero overflow across phone, landscape, tablet and desktop sizes in light and dark',
        (WidgetTester tester) async {
      const List<Size> sizes = <Size>[
        Size(320, 568),
        Size(360, 640),
        Size(640, 360),
        Size(840, 500),
        Size(1280, 800),
      ];
      for (final ThemeData theme in <ThemeData>[
        AppTheme.light,
        AppTheme.dark
      ]) {
        for (final Size size in sizes) {
          _setViewSize(tester, size);
          await tester.pumpWidget(
            _wrap(
              const Scaffold(body: BenchmarkScreen()),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'initial overflow at $size',
          );

          // Lay out and verify key interactive controls are tappable.
          await _tapVisible(
            tester,
            find.byKey(const Key('benchmark-submit-button')),
          );
          expect(tester.takeException(), isNull, reason: 'submit at $size');

          await _tapVisible(
            tester,
            find.byKey(
              Key('benchmark-preset-${sampleBackendEntry.id}'),
            ),
          );
          expect(
            _salaryText(tester),
            sampleBackendEntry.baseSalary.round().toString(),
            reason: 'preset apply at $size',
          );
          expect(tester.takeException(), isNull);

          await _enterSalary(tester, 'bad-input');
          await _tapVisible(
            tester,
            find.byKey(const Key('benchmark-submit-button')),
          );
          expect(
            find.text(BenchmarkFormValidators.salaryInvalidMessage),
            findsOneWidget,
            reason: 'error visible at $size',
          );
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}
