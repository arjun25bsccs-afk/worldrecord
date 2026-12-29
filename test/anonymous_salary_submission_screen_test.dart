import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/anonymous_salary_submission_screen.dart';
import 'package:salary_scope/screens/main_navigation_screen.dart';
import 'package:salary_scope/screens/profile_screen.dart';
import 'package:salary_scope/screens/trends_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/anonymous_submission.dart';
import 'package:salary_scope/utils/benchmark_form_validators.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/utils/market_benchmark.dart';
import 'package:salary_scope/widgets/widgets.dart';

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

Future<void> _enterFieldText(
  WidgetTester tester,
  Key fieldKey,
  String text,
) async {
  await _settleSnackbars(tester);
  final Finder fieldFinder = find.byKey(fieldKey);
  await tester.ensureVisible(fieldFinder);
  await tester.pumpAndSettle();
  final Finder editable = find.descendant(
    of: fieldFinder,
    matching: find.byType(EditableText),
  );
  await tester.enterText(editable, text);
  await tester.pumpAndSettle();
}

String _fieldValue(WidgetTester tester, Key fieldKey) {
  return tester
      .widget<TextField>(
        find.descendant(
          of: find.byKey(fieldKey),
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
  await _settleSnackbars(tester);
  final Finder dropdown = find.byKey(dropdownKey);
  await tester.ensureVisible(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(optionLabel).last);
  await tester.pumpAndSettle();
}

Future<void> _fillValidSegment(WidgetTester tester) async {
  await _selectDropdown(
    tester,
    const Key('anon-sub-role-dropdown'),
    sampleFlutterRole.title,
  );
  await _selectDropdown(
    tester,
    const Key('anon-sub-city-dropdown'),
    sampleBengaluru.city,
  );
  await _selectDropdown(
    tester,
    const Key('anon-sub-experience-dropdown'),
    sampleMidExperience.displayName,
  );
  await _selectDropdown(
    tester,
    const Key('anon-sub-company-size-dropdown'),
    sampleLarge.label,
  );
}

Future<void> _fillValidForm(
  WidgetTester tester, {
  String salary = '1800000',
  String bonus = '150000',
}) async {
  await _fillValidSegment(tester);
  await _enterFieldText(
    tester,
    const Key('anon-sub-salary-field'),
    salary,
  );
  if (bonus.isNotEmpty) {
    await _enterFieldText(
      tester,
      const Key('anon-sub-bonus-field'),
      bonus,
    );
  }
}

Future<void> _jumpAnonScroll(WidgetTester tester, double fraction) async {
  final Finder scrollable = find
      .descendant(
        of: find.byKey(const Key('anon-sub-scroll')),
        matching: find.byType(Scrollable),
      )
      .first;
  final ScrollableState state = tester.state<ScrollableState>(scrollable);
  final ScrollPosition position = state.position;
  position.jumpTo(position.maxScrollExtent * fraction);
  await tester.pumpAndSettle();
}

Future<void> _jumpProfileScroll(WidgetTester tester, double fraction) async {
  final Finder scrollView = find
      .descendant(
        of: find.byType(ProfileScreen),
        matching: find.byType(Scrollable),
      )
      .first;
  final ScrollableState state = tester.state<ScrollableState>(scrollView);
  final ScrollPosition position = state.position;
  position.jumpTo(position.maxScrollExtent * fraction);
  await tester.pumpAndSettle();
}

AnonymousSalarySubmission _sampleSubmission({
  String id = 'seed-1',
  double baseSalary = 1650000,
  double bonus = 100000,
  String currency = 'INR',
  SalaryPeriod period = SalaryPeriod.yearly,
}) {
  return AnonymousSalarySubmission(
    id: id,
    role: sampleFlutterRole,
    location: sampleBengaluru,
    experience: sampleMidExperience,
    companySize: sampleLarge,
    baseSalary: baseSalary,
    bonus: bonus,
    currency: currency,
    period: period,
    recordedAt: DateTime.utc(2026, 12, 29, 9, 30),
  );
}

void main() {
  group('AnonymousSubmissionValidators (pure)', () {
    test('job role, city, company size and experience reuse benchmark rules',
        () {
      expect(
        AnonymousSubmissionValidators.jobRole(null),
        BenchmarkFormValidators.jobRole(null),
      );
      expect(AnonymousSubmissionValidators.jobRole('   '), isNotNull);
      expect(AnonymousSubmissionValidators.jobRole('role-flutter'), isNull);

      expect(
        AnonymousSubmissionValidators.city(null),
        BenchmarkFormValidators.city(null),
      );
      expect(AnonymousSubmissionValidators.city(''), isNotNull);
      expect(AnonymousSubmissionValidators.city('loc-london'), isNull);

      expect(
        AnonymousSubmissionValidators.companySize(null),
        BenchmarkFormValidators.companySize(null),
      );
      expect(AnonymousSubmissionValidators.companySize(' '), isNotNull);
      expect(AnonymousSubmissionValidators.companySize('size-large'), isNull);

      expect(
        AnonymousSubmissionValidators.experience(null),
        'Select your experience range',
      );
      expect(AnonymousSubmissionValidators.experience(-1), isNotNull);
      expect(AnonymousSubmissionValidators.experience(0), isNull);
      expect(AnonymousSubmissionValidators.experience(6), isNull);
    });

    test('salary validator accepts grouped numbers and rejects bad input', () {
      for (final String? bad in <String?>[null, '', '   ']) {
        expect(
          AnonymousSubmissionValidators.salary(bad),
          BenchmarkFormValidators.salaryRequiredMessage,
        );
      }
      for (final String bad in <String>[
        'abc',
        '12x',
        'NaN',
        'Infinity',
        '-Infinity',
      ]) {
        expect(
          AnonymousSubmissionValidators.salary(bad),
          BenchmarkFormValidators.salaryInvalidMessage,
          reason: bad,
        );
      }
      for (final String nonPositive in <String>['0', '0.0', '-50000', '-0.5']) {
        expect(
          AnonymousSubmissionValidators.salary(nonPositive),
          BenchmarkFormValidators.salaryNotPositiveMessage,
          reason: nonPositive,
        );
      }
      for (final String tooLarge in <String>[
        '1000000000',
        '99999999999',
      ]) {
        expect(
          AnonymousSubmissionValidators.salary(tooLarge),
          BenchmarkFormValidators.salaryTooLargeMessage,
          reason: tooLarge,
        );
      }
      for (final String valid in <String>[
        '0.5',
        '1500000',
        '16,50,000',
        '  85000  ',
      ]) {
        expect(AnonymousSubmissionValidators.salary(valid), isNull);
        expect(AnonymousSubmissionValidators.isValidSalary(valid), isTrue);
      }
    });

    test('optional bonus allows blank/zero and rejects invalid amounts', () {
      expect(AnonymousSubmissionValidators.bonus(null), isNull);
      expect(AnonymousSubmissionValidators.bonus(''), isNull);
      expect(AnonymousSubmissionValidators.bonus('   '), isNull);
      expect(AnonymousSubmissionValidators.bonus('0'), isNull);
      expect(AnonymousSubmissionValidators.bonus('1,20,000'), isNull);

      expect(
        AnonymousSubmissionValidators.bonus('abc'),
        AnonymousSubmissionValidators.bonusInvalidMessage,
      );
      expect(
        AnonymousSubmissionValidators.bonus('NaN'),
        AnonymousSubmissionValidators.bonusInvalidMessage,
      );
      expect(
        AnonymousSubmissionValidators.bonus('-1'),
        AnonymousSubmissionValidators.bonusNegativeMessage,
      );
      expect(
        AnonymousSubmissionValidators.bonus('1000000000'),
        AnonymousSubmissionValidators.bonusTooLargeMessage,
      );
    });

    test('currency, period and annualization helpers', () {
      expect(
        AnonymousSubmissionValidators.currency(null),
        AnonymousSubmissionValidators.currencyRequiredMessage,
      );
      expect(
        AnonymousSubmissionValidators.currency('  '),
        AnonymousSubmissionValidators.currencyRequiredMessage,
      );
      expect(
        AnonymousSubmissionValidators.currency('EUR'),
        AnonymousSubmissionValidators.currencyUnsupportedMessage,
      );
      expect(AnonymousSubmissionValidators.currency('INR'), isNull);
      expect(AnonymousSubmissionValidators.currency('gbp'), isNull);

      expect(
        AnonymousSubmissionValidators.period(null),
        AnonymousSubmissionValidators.periodRequiredMessage,
      );
      expect(
        AnonymousSubmissionValidators.period(SalaryPeriod.hourly),
        AnonymousSubmissionValidators.periodUnsupportedMessage,
      );
      expect(
        AnonymousSubmissionValidators.period(SalaryPeriod.yearly),
        isNull,
      );
      expect(
        AnonymousSubmissionValidators.period(SalaryPeriod.monthly),
        isNull,
      );

      expect(
          AnonymousSubmissionValidators.annualMultiplier(SalaryPeriod.yearly),
          1.0);
      expect(
          AnonymousSubmissionValidators.annualMultiplier(SalaryPeriod.monthly),
          12.0);
      expect(
        AnonymousSubmissionValidators.toAnnualAmount(
            125000, SalaryPeriod.monthly),
        1500000,
      );
    });

    test('areFieldsValid checks every required dimension together', () {
      bool check({
        JobRole? role = sampleFlutterRole,
        Location? location = sampleBengaluru,
        ExperienceRange? experience = sampleMidExperience,
        CompanySize? size = sampleLarge,
        String? salary = '1650000',
        String? bonus = '',
        String? currency = 'INR',
        SalaryPeriod? period = SalaryPeriod.yearly,
      }) {
        return AnonymousSubmissionValidators.areFieldsValid(
          role: role,
          location: location,
          experienceRange: experience,
          companySizeValue: size,
          baseSalaryText: salary,
          bonusText: bonus,
          currencyCode: currency,
          periodValue: period,
        );
      }

      expect(check(), isTrue);
      expect(check(role: null), isFalse);
      expect(check(role: JobRole.empty()), isFalse);
      expect(check(location: null), isFalse);
      expect(check(experience: null), isFalse);
      expect(check(experience: ExperienceRange.empty()), isFalse);
      expect(check(size: null), isFalse);
      expect(check(size: CompanySize.empty()), isFalse);
      expect(check(salary: '0'), isFalse);
      expect(check(bonus: '-5'), isFalse);
      expect(check(currency: 'EUR'), isFalse);
      expect(check(period: SalaryPeriod.hourly), isFalse);
      expect(check(period: null), isFalse);
    });
  });

  group('AnonymousSalarySubmission model & local store (pure)', () {
    test('annualization, totalCompensation and toSalaryEntry are consistent',
        () {
      final AnonymousSalarySubmission monthly = _sampleSubmission(
        baseSalary: 120000,
        bonus: 10000,
        currency: 'INR',
        period: SalaryPeriod.monthly,
      );

      expect(monthly.isLocalOnly, isTrue);
      expect(monthly.isValid, isTrue);
      expect(monthly.totalCompensation, 130000);
      expect(monthly.annualBaseSalary, 1440000);
      expect(monthly.annualBonus, 120000);
      expect(monthly.annualTotalCompensation, 1560000);
      expect(monthly.periodShortLabel, 'month');

      final SalaryEntry entry = monthly.toSalaryEntry();
      expect(entry.id, monthly.id);
      expect(entry.role, monthly.role);
      expect(entry.location, monthly.location);
      expect(entry.experience, monthly.experience);
      expect(entry.companySize, monthly.companySize);
      expect(entry.baseSalary, 1440000);
      expect(entry.bonus, 120000);
      expect(entry.equity, 0);
      expect(entry.currency, 'INR');
      expect(entry.period, SalaryPeriod.yearly);
      expect(entry.recordedAt, monthly.recordedAt);
      expect(entry.isValid, isTrue);
    });

    test('JSON round-trip preserves value and stores zero PII keys', () {
      final AnonymousSalarySubmission original = _sampleSubmission(
        id: 'anon-json-1',
        baseSalary: 145000,
        bonus: 5000,
        currency: 'GBP',
        period: SalaryPeriod.monthly,
      ).copyWith(location: sampleLondon);

      final Map<String, dynamic> json = original.toJson();
      expect(json.keys.toSet(), <String>{
        'id',
        'role',
        'location',
        'experience',
        'companySize',
        'baseSalary',
        'bonus',
        'currency',
        'period',
        'recordedAt',
      });

      final AnonymousSalarySubmission restored =
          AnonymousSalarySubmission.fromJson(json);
      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
      expect(restored.toJson(), json);

      // Defensive parsing never throws on null or malformed payloads.
      expect(
        AnonymousSalarySubmission.fromJson(null).baseSalary,
        0.0,
      );
      expect(
        AnonymousSalarySubmission.fromJson(<String, dynamic>{
          'baseSalary': 'oops',
          'bonus': double.nan,
          'period': 'unknown-period',
        }).period,
        SalaryPeriod.yearly,
      );

      final AnonymousSalarySubmission copy = original.copyWith(
        bonus: 7500,
      );
      expect(copy.bonus, 7500);
      expect(copy.id, original.id);
      expect(copy.role, original.role);
      expect(original.copyWith(), original);
    });

    test('store adds newest-first, validates input, removes and clears', () {
      int tick = 0;
      final AnonymousSubmissionStore store = AnonymousSubmissionStore(
        clock: () => DateTime.utc(2026, 12, 29, 12, 0, tick++),
      );
      expect(store.isEmpty, isTrue);
      expect(store.count, 0);
      expect(store.entries, isEmpty);

      final AnonymousSalarySubmission first = store.addSubmission(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleMidExperience,
        companySize: sampleLarge,
        baseSalary: 1600000,
        bonus: 100000,
        currencyCode: 'inr',
      );
      expect(first.currency, 'INR');
      expect(first.isLocalOnly, isTrue);
      expect(first.recordedAt, DateTime.utc(2026, 12, 29, 12, 0, 0));

      final AnonymousSalarySubmission second = store.addSubmission(
        role: sampleBackendRole,
        location: sampleRemoteGlobal,
        experience: sampleSeniorExperience,
        companySize: sampleEnterprise,
        baseSalary: 155000,
        currencyCode: 'USD',
        period: SalaryPeriod.monthly,
        id: first.id, // Duplicate id must be replaced with a unique one.
      );
      expect(second.id, isNot(first.id));
      expect(store.count, 2);
      expect(store.entries.first.id, second.id);
      expect(store.entries.last.id, first.id);

      // Unmodifiable snapshot cannot be mutated externally.
      expect(
        () => store.entries.add(first),
        throwsA(isA<UnsupportedError>()),
      );

      expect(store.entriesForRole(sampleFlutterRole.id), hasLength(1));
      expect(store.entriesForCity(sampleRemoteGlobal.id), hasLength(1));
      expect(store.entriesForRole('role-missing'), isEmpty);

      // Invalid submissions throw ArgumentError and never enter the store.
      final List<void Function()> invalidCalls = <void Function()>[
        () => store.addSubmission(
              role: sampleFlutterRole,
              location: sampleBengaluru,
              experience: sampleMidExperience,
              companySize: sampleLarge,
              baseSalary: 0,
              currencyCode: 'INR',
            ),
        () => store.addSubmission(
              role: sampleFlutterRole,
              location: sampleBengaluru,
              experience: sampleMidExperience,
              companySize: sampleLarge,
              baseSalary: -100,
              currencyCode: 'INR',
            ),
        () => store.addSubmission(
              role: sampleFlutterRole,
              location: sampleBengaluru,
              experience: sampleMidExperience,
              companySize: sampleLarge,
              baseSalary: double.nan,
              currencyCode: 'INR',
            ),
        () => store.addSubmission(
              role: sampleFlutterRole,
              location: sampleBengaluru,
              experience: sampleMidExperience,
              companySize: sampleLarge,
              baseSalary: 1000000000,
              currencyCode: 'INR',
            ),
        () => store.addSubmission(
              role: sampleFlutterRole,
              location: sampleBengaluru,
              experience: sampleMidExperience,
              companySize: sampleLarge,
              baseSalary: 100000,
              bonus: -1,
              currencyCode: 'INR',
            ),
        () => store.addSubmission(
              role: sampleFlutterRole,
              location: sampleBengaluru,
              experience: sampleMidExperience,
              companySize: sampleLarge,
              baseSalary: 100000,
              currencyCode: 'EUR',
            ),
        () => store.addSubmission(
              role: sampleFlutterRole,
              location: sampleBengaluru,
              experience: sampleMidExperience,
              companySize: sampleLarge,
              baseSalary: 100000,
              currencyCode: 'INR',
              period: SalaryPeriod.hourly,
            ),
        () => store.addSubmission(
              role: JobRole.empty(),
              location: sampleBengaluru,
              experience: sampleMidExperience,
              companySize: sampleLarge,
              baseSalary: 100000,
              currencyCode: 'INR',
            ),
        () => store.addSubmission(
              role: sampleFlutterRole,
              location: sampleBengaluru,
              experience: ExperienceRange.empty(),
              companySize: sampleLarge,
              baseSalary: 100000,
              currencyCode: 'INR',
            ),
      ];
      for (final void Function() call in invalidCalls) {
        expect(call, throwsArgumentError);
        expect(store.count, 2);
      }

      expect(store.removeById('missing-id'), isFalse);
      expect(store.removeById(first.id), isTrue);
      expect(store.count, 1);
      expect(store.removeById(first.id), isFalse);

      store.clear();
      expect(store.isEmpty, isTrue);
      expect(store.count, 0);
    });

    test('store constructor accepts initial entries and never shares them', () {
      final AnonymousSalarySubmission seed = _sampleSubmission();
      final AnonymousSubmissionStore a = AnonymousSubmissionStore(
          initialEntries: <AnonymousSalarySubmission>[seed]);
      final AnonymousSubmissionStore b = AnonymousSubmissionStore();
      expect(a.count, 1);
      expect(b.count, 0);
      a.clear();
      expect(a.count, 0);
      expect(seed.id, 'seed-1'); // Immutable value object unaffected.
    });
  });

  group('AnonymousSalarySubmissionScreen widget behavior', () {
    testWidgets(
        'renders validated five-area form, anonymous explanation and local-only empty state',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      await tester.pumpWidget(
        _wrap(const AnonymousSalarySubmissionScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(AppTopBar), findsOneWidget);
      expect(find.byType(AppBottomNav), findsNothing);

      expect(find.byKey(const Key('anon-sub-privacy-card')), findsOneWidget);
      expect(find.text('Why your submission stays anonymous'), findsOneWidget);
      expect(find.byKey(const Key('anon-sub-privacy-pii')), findsOneWidget);
      expect(find.byKey(const Key('anon-sub-privacy-local')), findsOneWidget);
      expect(
          find.byKey(const Key('anon-sub-privacy-separate')), findsOneWidget);
      expect(
        find.textContaining('never uploaded, synced or emailed',
            findRichText: true),
        findsWidgets,
      );

      // Exactly the five required areas plus optional salary refinements.
      for (final String label in <String>[
        'Job role',
        'City',
        'Experience',
        'Company size',
        'Base salary',
        'Bonus (optional)',
        'Currency',
        'Pay period',
      ]) {
        await tester.ensureVisible(find.text(label).first);
        await tester.pumpAndSettle();
        expect(find.text(label), findsOneWidget, reason: label);
      }

      // No name/email/phone/employer/free-text note inputs exist: only the
      // two numeric pay fields use AppTextField.
      expect(find.byType(AppTextField), findsNWidgets(2));

      expect(find.byKey(const Key('anon-sub-local-empty')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('anon-sub-local-count'))).data,
        '0',
      );
      expect(find.byKey(const Key('anon-sub-success-card')), findsNothing);
      expect(find.byKey(const Key('anon-sub-clear-all-button')), findsNothing);
      expect(find.text('Select a job role'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty submit shows all required errors and stores nothing',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      final AnonymousSubmissionStore store = AnonymousSubmissionStore();
      int callbackCount = 0;
      await tester.pumpWidget(
        _wrap(
          AnonymousSalarySubmissionScreen(
            store: store,
            onSubmitted: (_) => callbackCount++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );

      expect(find.text('Select a job role'), findsOneWidget);
      expect(find.text('Select a city'), findsOneWidget);
      expect(find.text('Select your experience range'), findsOneWidget);
      expect(find.text('Select a company size'), findsOneWidget);
      expect(
        find.text(BenchmarkFormValidators.salaryRequiredMessage),
        findsOneWidget,
      );
      expect(find.text('Bonus cannot be negative'), findsNothing);
      expect(store.count, 0);
      expect(callbackCount, 0);
      expect(find.byKey(const Key('anon-sub-success-card')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('salary and optional bonus error messages surface in Form',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      final AnonymousSubmissionStore store = AnonymousSubmissionStore();
      await tester.pumpWidget(
        _wrap(AnonymousSalarySubmissionScreen(store: store)),
      );
      await tester.pumpAndSettle();

      await _fillValidSegment(tester);

      Future<void> expectSalaryError(String input, String message) async {
        await _enterFieldText(
          tester,
          const Key('anon-sub-salary-field'),
          input,
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('anon-sub-submit-button')),
        );
        expect(find.text(message), findsOneWidget, reason: 'salary "$input"');
        expect(store.count, 0);
        expect(tester.takeException(), isNull);
      }

      await expectSalaryError(
        '',
        BenchmarkFormValidators.salaryRequiredMessage,
      );
      await expectSalaryError(
        'abc',
        BenchmarkFormValidators.salaryInvalidMessage,
      );
      await expectSalaryError(
        '0',
        BenchmarkFormValidators.salaryNotPositiveMessage,
      );
      await expectSalaryError(
        '-45000',
        BenchmarkFormValidators.salaryNotPositiveMessage,
      );
      await expectSalaryError(
        '1000000000',
        BenchmarkFormValidators.salaryTooLargeMessage,
      );

      await _enterFieldText(
        tester,
        const Key('anon-sub-salary-field'),
        '16,50,000',
      );
      for (final MapEntry<String, String> case_ in <String, String>{
        'abc': AnonymousSubmissionValidators.bonusInvalidMessage,
        '-10': AnonymousSubmissionValidators.bonusNegativeMessage,
        '1000000000': AnonymousSubmissionValidators.bonusTooLargeMessage,
      }.entries) {
        await _enterFieldText(
          tester,
          const Key('anon-sub-bonus-field'),
          case_.key,
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('anon-sub-submit-button')),
        );
        expect(find.text(case_.value), findsOneWidget, reason: case_.key);
        expect(store.count, 0);
      }

      // Blank bonus is valid; comma-grouped salary and bonus parse cleanly.
      await _enterFieldText(
        tester,
        const Key('anon-sub-bonus-field'),
        '1,20,000',
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(store.count, 1);
      expect(store.entries.single.baseSalary, 1650000);
      expect(store.entries.single.bonus, 120000);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'valid submit stores locally, notifies callback and updates local entries list',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      final DateTime fixedNow = DateTime.utc(2026, 12, 29, 15, 45);
      final AnonymousSubmissionStore store = AnonymousSubmissionStore(
        clock: () => fixedNow,
      );
      final List<AnonymousSalarySubmission> received =
          <AnonymousSalarySubmission>[];
      await tester.pumpWidget(
        _wrap(
          AnonymousSalarySubmissionScreen(
            store: store,
            onSubmitted: received.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _fillValidForm(tester, salary: '1800000', bonus: '150000');
      expect(
        find.textContaining(CurrencyFormatter.full(1950000, 'INR')),
        findsWidgets,
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );

      expect(store.count, 1);
      expect(received, hasLength(1));
      final AnonymousSalarySubmission saved = received.single;
      expect(saved.role.id, sampleFlutterRole.id);
      expect(saved.location.id, sampleBengaluru.id);
      expect(saved.experience.minYears, sampleMidExperience.minYears);
      expect(saved.companySize.id, sampleLarge.id);
      expect(saved.baseSalary, 1800000);
      expect(saved.bonus, 150000);
      expect(saved.currency, 'INR');
      expect(saved.period, SalaryPeriod.yearly);
      expect(saved.recordedAt, fixedNow);
      expect(saved.isLocalOnly, isTrue);

      expect(find.byKey(const Key('anon-sub-success-card')), findsOneWidget);
      expect(
        find.byKey(const Key('anon-sub-success-title')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('anon-sub-local-empty')), findsNothing);
      expect(find.byKey(Key('anon-sub-entry-${saved.id}')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('anon-sub-local-count'))).data,
        '1',
      );
      expect(
        find.text('Saved on this device only · Never uploaded or emailed'),
        findsOneWidget,
      );

      // Second submission is stored newest-first and list reflects both.
      await _enterFieldText(
        tester,
        const Key('anon-sub-salary-field'),
        '2000000',
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(store.count, 2);
      expect(received, hasLength(2));
      expect(store.entries.first.baseSalary, 2000000);
      expect(store.entries.last.id, saved.id);
      expect(
        tester.widget<Text>(find.byKey(const Key('anon-sub-local-count'))).data,
        '2',
      );
      expect(
        find.byKey(Key('anon-sub-entry-${store.entries.first.id}')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'changing city auto-selects currency and converts valid salary and bonus via offline FX',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      final AnonymousSubmissionStore store = AnonymousSubmissionStore();
      await tester.pumpWidget(
        _wrap(AnonymousSalarySubmissionScreen(store: store)),
      );
      await tester.pumpAndSettle();

      await _enterFieldText(
        tester,
        const Key('anon-sub-salary-field'),
        '840000',
      );
      await _enterFieldText(
        tester,
        const Key('anon-sub-bonus-field'),
        '84000',
      );

      await _selectDropdown(
        tester,
        const Key('anon-sub-city-dropdown'),
        sampleLondon.city,
      );
      expect(_fieldValue(tester, const Key('anon-sub-salary-field')), '8000');
      expect(_fieldValue(tester, const Key('anon-sub-bonus-field')), '800');
      expect(
        tester.widget<Text>(find.text('GBP')).data,
        'GBP',
      );

      await _selectDropdown(
        tester,
        const Key('anon-sub-city-dropdown'),
        sampleRemoteGlobal.city,
      );
      expect(
        _fieldValue(tester, const Key('anon-sub-salary-field')),
        (MarketBenchmark.convert(8000, 'GBP', 'USD')).round().toString(),
      );
      expect(
        _fieldValue(tester, const Key('anon-sub-bonus-field')),
        (MarketBenchmark.convert(800, 'GBP', 'USD')).round().toString(),
      );

      // Manually overriding currency prevents further auto-conversion on city change.
      await _selectDropdown(
        tester,
        const Key('anon-sub-currency-dropdown'),
        'USD',
      );
      await _enterFieldText(
        tester,
        const Key('anon-sub-salary-field'),
        '95000',
      );
      await _selectDropdown(
        tester,
        const Key('anon-sub-city-dropdown'),
        sampleBengaluru.city,
      );
      expect(_fieldValue(tester, const Key('anon-sub-salary-field')), '95000');
      expect(find.text('USD'), findsOneWidget);

      await _fillValidSegment(tester);
      // _fillValidSegment selects Bengaluru again, but manual USD stays.
      expect(find.text('USD'), findsOneWidget);
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(store.count, 1);
      expect(store.entries.single.currency, 'USD');
      expect(store.entries.single.baseSalary, 95000);
      expect(tester.takeException(), isNull);
    });

    testWidgets('monthly pay period preview and annualized storage match',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      final AnonymousSubmissionStore store = AnonymousSubmissionStore();
      await tester.pumpWidget(
        _wrap(AnonymousSalarySubmissionScreen(store: store)),
      );
      await tester.pumpAndSettle();

      await _fillValidForm(tester, salary: '150000', bonus: '10000');
      await _selectDropdown(
        tester,
        const Key('anon-sub-period-dropdown'),
        'Monthly',
      );

      final double monthlyTotal = 160000;
      final double annualTotal = monthlyTotal * 12;
      expect(
        find.textContaining(CurrencyFormatter.full(monthlyTotal, 'INR')),
        findsOneWidget,
      );
      expect(
        find.textContaining(CurrencyFormatter.full(annualTotal, 'INR')),
        findsWidgets,
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(store.count, 1);
      final AnonymousSalarySubmission entry = store.entries.single;
      expect(entry.period, SalaryPeriod.monthly);
      expect(entry.baseSalary, 150000);
      expect(entry.bonus, 10000);
      expect(entry.totalCompensation, 160000);
      expect(entry.annualTotalCompensation, annualTotal);
      expect(entry.toSalaryEntry().baseSalary, 1800000);
      expect(entry.toSalaryEntry().bonus, 120000);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sample presets fill all fields and submit offline entries',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      final AnonymousSubmissionStore store = AnonymousSubmissionStore();
      await tester.pumpWidget(
        _wrap(AnonymousSalarySubmissionScreen(store: store)),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-preset-entry-001')),
      );
      expect(
          _fieldValue(tester, const Key('anon-sub-salary-field')), '1520000');
      expect(_fieldValue(tester, const Key('anon-sub-bonus-field')), '120000');
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(store.count, 1);
      expect(store.entries.first.currency, 'INR');
      expect(store.entries.first.location.id, sampleBengaluru.id);

      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-preset-entry-002')),
      );
      expect(_fieldValue(tester, const Key('anon-sub-salary-field')), '160000');
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(store.count, 2);
      expect(store.entries.first.currency, 'USD');
      expect(store.entries.first.role.id, sampleBackendRole.id);
      expect(tester.takeException(), isNull);
    });

    testWidgets('remove single local entry and clear-all update store and list',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      final AnonymousSubmissionStore store = AnonymousSubmissionStore();
      final AnonymousSalarySubmission older = store.addSubmission(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleMidExperience,
        companySize: sampleLarge,
        baseSalary: 1600000,
        currencyCode: 'INR',
      );
      final AnonymousSalarySubmission newer = store.addSubmission(
        role: sampleBackendRole,
        location: sampleRemoteGlobal,
        experience: sampleSeniorExperience,
        companySize: sampleEnterprise,
        baseSalary: 150000,
        currencyCode: 'USD',
      );

      await tester.pumpWidget(
        _wrap(AnonymousSalarySubmissionScreen(store: store)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(Key('anon-sub-entry-${older.id}')), findsOneWidget);
      expect(find.byKey(Key('anon-sub-entry-${newer.id}')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('anon-sub-local-count'))).data,
        '2',
      );

      await _tapVisible(
        tester,
        find.byKey(Key('anon-sub-delete-${newer.id}')),
      );
      expect(store.count, 1);
      expect(find.byKey(Key('anon-sub-entry-${newer.id}')), findsNothing);
      expect(find.byKey(Key('anon-sub-entry-${older.id}')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('anon-sub-local-count'))).data,
        '1',
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-clear-all-button')),
      );
      expect(store.isEmpty, isTrue);
      expect(find.byKey(Key('anon-sub-entry-${older.id}')), findsNothing);
      expect(find.byKey(const Key('anon-sub-local-empty')), findsOneWidget);
      expect(find.byKey(const Key('anon-sub-clear-all-button')), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const Key('anon-sub-local-count'))).data,
        '0',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('reset clears form fields without deleting saved local entries',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      final AnonymousSubmissionStore store = AnonymousSubmissionStore();
      await tester.pumpWidget(
        _wrap(AnonymousSalarySubmissionScreen(store: store)),
      );
      await tester.pumpAndSettle();

      await _fillValidForm(tester);
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(store.count, 1);

      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-reset-button')),
      );
      expect(_fieldValue(tester, const Key('anon-sub-salary-field')), '');
      expect(_fieldValue(tester, const Key('anon-sub-bonus-field')), '');
      expect(store.count, 1);
      expect(
        tester.widget<Text>(find.byKey(const Key('anon-sub-local-count'))).data,
        '1',
      );
      // Fresh Form state: no stale validation errors after reset.
      expect(find.text('Select a job role'), findsNothing);

      // Submitting right after reset validates again and adds nothing.
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(find.text('Select a job role'), findsOneWidget);
      expect(store.count, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('initial prefill values are honored without manual selection',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      final AnonymousSubmissionStore store = AnonymousSubmissionStore();
      await tester.pumpWidget(
        _wrap(
          AnonymousSalarySubmissionScreen(
            store: store,
            initialRole: sampleBackendRole,
            initialLocation: sampleLondon,
            initialExperience: sampleSeniorExperience,
            initialCompanySize: sampleEnterprise,
            initialSalary: 95000,
            initialBonus: 5000,
            initialPeriod: SalaryPeriod.monthly,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_fieldValue(tester, const Key('anon-sub-salary-field')), '95000');
      expect(_fieldValue(tester, const Key('anon-sub-bonus-field')), '5000');
      expect(find.text('GBP'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(store.count, 1);
      final AnonymousSalarySubmission saved = store.entries.single;
      expect(saved.role.id, sampleBackendRole.id);
      expect(saved.location.id, sampleLondon.id);
      expect(saved.currency, 'GBP');
      expect(saved.period, SalaryPeriod.monthly);
      expect(saved.baseSalary, 95000);
      expect(saved.bonus, 5000);
      expect(tester.takeException(), isNull);
    });

    testWidgets('separate default stores do not leak entries across screens',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      await tester.pumpWidget(
        _wrap(
          const AnonymousSalarySubmissionScreen(
            key: ValueKey<String>('first-instance'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _fillValidForm(tester, salary: '1500000', bonus: '');
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('anon-sub-local-count'))).data,
        '1',
      );

      // A brand-new screen with no injected store owns a fresh session store.
      await tester.pumpWidget(
        _wrap(
          const AnonymousSalarySubmissionScreen(
            key: ValueKey<String>('second-instance'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('anon-sub-local-count'))).data,
        '0',
      );
      expect(find.byKey(const Key('anon-sub-local-empty')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('embedded mode omits outer Scaffold and AppTopBar',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      final AnonymousSubmissionStore store = AnonymousSubmissionStore();
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: AnonymousSalarySubmissionScreen(
              embedded: true,
              store: store,
              initialRole: sampleFlutterRole,
              initialLocation: sampleBengaluru,
              initialExperience: sampleMidExperience,
              initialCompanySize: sampleLarge,
              initialSalary: 1700000,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(AppTopBar), findsNothing);
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(store.count, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('Entry points, hooks and shell compatibility', () {
    testWidgets('ProfileScreen pushes submission screen and updates count',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: ProfileScreen())),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('profile-anonymous-submit-button')),
        findsOneWidget,
      );
      expect(find.text('0 local entries in this session'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const Key('profile-anonymous-submit-button')),
      );
      expect(find.byType(AnonymousSalarySubmissionScreen), findsOneWidget);
      expect(find.byType(AppBottomNav), findsNothing);

      await _fillValidForm(tester, salary: '1750000', bonus: '');
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(find.byKey(const Key('anon-sub-success-card')), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(AnonymousSalarySubmissionScreen), findsNothing);
      expect(find.text('1 local entry in this session'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ProfileScreen onOpenAnonymousSubmission hook overrides push',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      int hookCalls = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: ProfileScreen(
              onOpenAnonymousSubmission: () => hookCalls++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('profile-anonymous-submit-button')),
      );
      expect(hookCalls, 1);
      expect(find.byType(AnonymousSalarySubmissionScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'MainNavigationScreen keeps 5 tabs, pushes M15 from Profile and preserves shell state',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(420, 900));
      expect(MainNavigationScreen.navItems, hasLength(5));
      expect(
        MainNavigationScreen.navItems
            .map((AppNavItem item) => item.label)
            .toList(),
        <String>['Home', 'Benchmark', 'Compare', 'Trends', 'Profile'],
      );
      expect(MainNavigationScreen.trendsIndex, 3);

      await tester.pumpWidget(
        _wrap(const MainNavigationScreen(initialIndex: 4)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBottomNav), findsOneWidget);
      await _tapVisible(
        tester,
        find.byKey(const Key('profile-sharing-switch')),
      );
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('profile-sharing-switch')),
            )
            .value,
        isTrue,
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('profile-anonymous-submit-button')),
      );
      expect(find.byType(AnonymousSalarySubmissionScreen), findsOneWidget);
      expect(find.byType(AppBottomNav), findsNothing);

      await _fillValidForm(tester);
      await _tapVisible(
        tester,
        find.byKey(const Key('anon-sub-submit-button')),
      );
      expect(find.byKey(const Key('anon-sub-success-card')), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('1 local entry in this session'), findsOneWidget);

      // Switch tabs via shell bottom nav: Profile switch state survives and
      // Trends tab remains index 3.
      await tester.tap(find.text('Trends').first);
      await tester.pumpAndSettle();
      expect(find.byType(TrendsScreen), findsOneWidget);

      await tester.tap(find.text('Profile').first);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('profile-sharing-switch')),
            )
            .value,
        isTrue,
      );
      expect(find.text('1 local entry in this session'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Overflow and light/dark sweeps', () {
    const List<Size> sizes = <Size>[
      Size(320, 568),
      Size(360, 640),
      Size(640, 360),
      Size(840, 500),
      Size(1280, 800),
    ];

    testWidgets(
        'AnonymousSalarySubmissionScreen has zero overflow on initial, error and populated states',
        (WidgetTester tester) async {
      for (final Size size in sizes) {
        _setViewSize(tester, size);
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark,
        ]) {
          final AnonymousSubmissionStore store = AnonymousSubmissionStore();
          store.addSubmission(
            role: sampleFlutterRole,
            location: sampleBengaluru,
            experience: sampleMidExperience,
            companySize: sampleLarge,
            baseSalary: 1850000,
            bonus: 125000,
            currencyCode: 'INR',
          );
          store.addSubmission(
            role: sampleBackendRole,
            location: sampleLondon,
            experience: sampleSeniorExperience,
            companySize: sampleEnterprise,
            baseSalary: 11250,
            bonus: 750,
            currencyCode: 'GBP',
            period: SalaryPeriod.monthly,
          );

          await tester.pumpWidget(
            _wrap(
              AnonymousSalarySubmissionScreen(
                key: ValueKey<String>(
                  'anon-sweep-${size.width}-${theme.brightness}',
                ),
                store: store,
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'initial at $size ${theme.brightness}',
          );

          for (final double fraction in <double>[0.25, 0.5, 0.75, 1.0]) {
            await _jumpAnonScroll(tester, fraction);
            expect(
              tester.takeException(),
              isNull,
              reason: 'initial scroll $fraction at $size ${theme.brightness}',
            );
          }

          // Trigger validation errors (empty salary after clearing prefill
          // via reset) and verify error layout has no overflow either.
          await _tapVisible(
            tester,
            find.byKey(const Key('anon-sub-reset-button')),
          );
          await _enterFieldText(
            tester,
            const Key('anon-sub-salary-field'),
            'abc',
          );
          await _tapVisible(
            tester,
            find.byKey(const Key('anon-sub-submit-button')),
          );
          for (final double fraction in <double>[0.0, 0.25, 0.5, 0.75, 1.0]) {
            await _jumpAnonScroll(tester, fraction);
            expect(
              tester.takeException(),
              isNull,
              reason: 'error scroll $fraction at $size ${theme.brightness}',
            );
          }
        }
      }
    });

    testWidgets(
        'ProfileScreen and MainNavigationScreen Profile tab have zero overflow with M15 card',
        (WidgetTester tester) async {
      for (final Size size in sizes) {
        _setViewSize(tester, size);
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark,
        ]) {
          await tester.pumpWidget(
            _wrap(
              Scaffold(
                body: ProfileScreen(
                  key: ValueKey<String>(
                    'profile-sweep-${size.width}-${theme.brightness}',
                  ),
                ),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          for (final double fraction in <double>[0.0, 0.5, 1.0]) {
            await _jumpProfileScroll(tester, fraction);
            expect(
              tester.takeException(),
              isNull,
              reason:
                  'standalone Profile at $size ${theme.brightness} @$fraction',
            );
          }

          await tester.pumpWidget(
            _wrap(
              MainNavigationScreen(
                key: ValueKey<String>(
                  'shell-sweep-${size.width}-${theme.brightness}',
                ),
                initialIndex: 4,
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          for (final double fraction in <double>[0.0, 0.5, 1.0]) {
            await _jumpProfileScroll(tester, fraction);
            expect(
              tester.takeException(),
              isNull,
              reason: 'shell Profile at $size ${theme.brightness} @$fraction',
            );
          }
        }
      }
    });
  });
}
