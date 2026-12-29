import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/benchmark_screen.dart';
import 'package:salary_scope/screens/compare_screen.dart';
import 'package:salary_scope/screens/main_navigation_screen.dart';
import 'package:salary_scope/screens/salary_comparison_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/benchmark_form_validators.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/utils/market_benchmark.dart';
import 'package:salary_scope/utils/salary_comparison.dart';
import 'package:salary_scope/widgets/widgets.dart';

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
  final Finder fieldFinder = find.byKey(
    const Key('salary-comparison-salary-field'),
  );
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
          of: find.byKey(const Key('salary-comparison-salary-field')),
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

MarketIndicatorBadge _heroBadge(WidgetTester tester) {
  return tester.widget<MarketIndicatorBadge>(
    find.byKey(const Key('salary-comparison-hero-badge')),
  );
}

AppCardVariant _indicatorVariant(WidgetTester tester, Key key) {
  return tester.widget<AppCard>(find.byKey(key)).variant;
}

void main() {
  group('MarketSalaryIndicator classification (pure)', () {
    test('classifies below, market-range and above bounds inclusively', () {
      expect(
        MarketSalaryIndicator.fromSalary(0, sampleInrRange),
        MarketSalaryIndicator.belowMarket,
      );
      expect(
        MarketSalaryIndicator.fromSalary(1199999, sampleInrRange),
        MarketSalaryIndicator.belowMarket,
      );
      expect(
        MarketSalaryIndicator.fromSalary(1200000, sampleInrRange),
        MarketSalaryIndicator.marketRange,
      );
      expect(
        MarketSalaryIndicator.fromSalary(1650000, sampleInrRange),
        MarketSalaryIndicator.marketRange,
      );
      expect(
        MarketSalaryIndicator.fromSalary(2200000, sampleInrRange),
        MarketSalaryIndicator.marketRange,
      );
      expect(
        MarketSalaryIndicator.fromSalary(2200001, sampleInrRange),
        MarketSalaryIndicator.aboveMarket,
      );
      expect(
        MarketSalaryIndicator.fromSalary(5000000, sampleInrRange),
        MarketSalaryIndicator.aboveMarket,
      );

      expect(MarketSalaryIndicator.belowMarket.label, 'Below market');
      expect(MarketSalaryIndicator.marketRange.label, 'Market range');
      expect(MarketSalaryIndicator.aboveMarket.label, 'Above market');
    });

    test('track fractions are continuous at boundaries and always in 0..1', () {
      expect(
        SalaryComparisonTrack.markerFraction(1200000, sampleInrRange),
        closeTo(1 / 3, 1e-9),
      );
      expect(
        SalaryComparisonTrack.markerFraction(2200000, sampleInrRange),
        closeTo(2 / 3, 1e-9),
      );
      expect(
        SalaryComparisonTrack.markerFraction(600000, sampleInrRange),
        lessThan(1 / 3),
      );
      expect(
        SalaryComparisonTrack.markerFraction(3000000, sampleInrRange),
        greaterThan(2 / 3),
      );
      for (final double value in <double>[
        -500,
        0,
        1000000,
        1650000,
        2500000,
        1e12,
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        final double fraction = SalaryComparisonTrack.markerFraction(
          value,
          sampleInrRange,
        );
        expect(fraction.isFinite, isTrue, reason: 'finite for $value');
        expect(fraction, inInclusiveRange(0, 1), reason: 'clamped for $value');
      }
      final double median =
          SalaryComparisonTrack.medianFraction(sampleInrRange);
      expect(median, greaterThan(1 / 3));
      expect(median, lessThan(2 / 3));
    });
  });

  group('SalaryComparisonData (pure offline builders)', () {
    test('convertRange normalizes all bounds using offline FX', () {
      final SalaryRange usd = SalaryComparisonData.convertRange(
        sampleInrRange,
        'USD',
      );
      expect(usd.currency, 'USD');
      expect(
        usd.min,
        MarketBenchmark.convert(sampleInrRange.min, 'INR', 'USD')
            .roundToDouble(),
      );
      expect(
        usd.median,
        MarketBenchmark.convert(sampleInrRange.median, 'INR', 'USD')
            .roundToDouble(),
      );
      expect(
        usd.max,
        MarketBenchmark.convert(sampleInrRange.max, 'INR', 'USD')
            .roundToDouble(),
      );
      expect(usd.sampleSize, sampleInrRange.sampleSize);
      expect(SalaryComparisonData.convertRange(sampleInrRange, 'INR'),
          sampleInrRange);
    });

    test('builds expected comparison lists per dimension with currency match',
        () {
      const List<(SalaryComparisonDimension, int)> cases =
          <(SalaryComparisonDimension, int)>[
        (SalaryComparisonDimension.role, 3),
        (SalaryComparisonDimension.city, 3),
        (SalaryComparisonDimension.experience, 4),
        (SalaryComparisonDimension.companySize, 4),
      ];
      for (final (SalaryComparisonDimension dim, int expectedCount) in cases) {
        final List<MarketRangeComparison> rows =
            SalaryComparisonData.comparisonsFor(
          dimension: dim,
          salary: 1650000,
          role: sampleFlutterRole,
          location: sampleBengaluru,
          experience: sampleMidExperience,
          companySize: sampleLarge,
        );
        expect(rows, hasLength(expectedCount), reason: dim.label);
        for (final MarketRangeComparison row in rows) {
          expect(row.range.currency, 'INR');
          expect(row.salary, 1650000);
          expect(
            row.indicator,
            MarketSalaryIndicator.fromSalary(row.salary, row.range),
            reason: '${dim.label}: ${row.title}',
          );
          final bool isOwnSegment = switch (dim) {
            SalaryComparisonDimension.role =>
              row.role.id == sampleFlutterRole.id,
            SalaryComparisonDimension.city =>
              row.location.id == sampleBengaluru.id,
            SalaryComparisonDimension.experience =>
              row.experience.minYears == sampleMidExperience.minYears,
            SalaryComparisonDimension.companySize =>
              row.companySize.id == sampleLarge.id,
          };
          if (isOwnSegment) {
            expect(row.indicator, MarketSalaryIndicator.marketRange);
          }
        }
      }

      final List<MarketRangeComparison> cityRows =
          SalaryComparisonData.comparisonsFor(
        dimension: SalaryComparisonDimension.city,
        salary: 1650000,
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );
      final MarketRangeComparison london = cityRows.firstWhere(
        (MarketRangeComparison r) => r.location.id == sampleLondon.id,
      );
      expect(london.nativeCurrency, 'GBP');
      expect(london.wasConverted, isTrue);
      final SalaryRange nativeLondon = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleLondon,
      );
      expect(
        london.range.median,
        MarketBenchmark.convert(nativeLondon.median, 'GBP', 'INR')
            .roundToDouble(),
      );
    });

    test('describePosition produces explicit range explanations', () {
      expect(
        SalaryComparisonData.describePosition(960000, sampleInrRange),
        contains('below the'),
      );
      expect(
        SalaryComparisonData.describePosition(1650000, sampleInrRange),
        contains('Inside the'),
      );
      expect(
        SalaryComparisonData.describePosition(2640000, sampleInrRange),
        contains('above the'),
      );
      expect(
        CurrencyFormatter.full(sampleInrRange.min, 'INR'),
        '₹12,00,000',
      );
    });
  });

  group('MarketIndicatorBadge and SalaryComparisonBar widgets', () {
    testWidgets('badges show clear icon + label for all three indicators',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(320, 568));
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                MarketIndicatorBadge(
                    indicator: MarketSalaryIndicator.belowMarket),
                MarketIndicatorBadge(
                    indicator: MarketSalaryIndicator.marketRange),
                MarketIndicatorBadge(
                    indicator: MarketSalaryIndicator.aboveMarket),
                MarketIndicatorBadge(
                  indicator: MarketSalaryIndicator.marketRange,
                  caption: '+4.2% vs median',
                  onDark: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Below market'), findsOneWidget);
      expect(find.text('Market range'), findsWidgets);
      expect(find.text('Above market'), findsOneWidget);
      expect(find.byIcon(Icons.south_rounded), findsOneWidget);
      expect(find.byIcon(Icons.north_rounded), findsOneWidget);
      expect(find.text('+4.2% vs median'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'SalaryComparisonBar renders three labelled zones without overflow',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(320, 568));
      for (final bool onDark in <bool>[false, true]) {
        await tester.pumpWidget(
          _wrap(
            Scaffold(
              backgroundColor: onDark ? AppColors.navy : null,
              body: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SalaryComparisonBar(
                  range: sampleInrRange,
                  markerValue: 2640000,
                  onDark: onDark,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Below market'), findsOneWidget);
        expect(find.text('Market range'), findsOneWidget);
        expect(find.text('Above market'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('SalaryComparisonScreen indicators, validation and sample data', () {
    testWidgets('renders all fields, comparison bar and three indicator labels',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const SalaryComparisonScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(AppTopBar), findsOneWidget);
      expect(find.text('Salary comparison'), findsOneWidget);
      expect(find.byType(Form), findsOneWidget);

      expect(find.text('Current salary'), findsOneWidget);
      expect(find.text('Job role'), findsOneWidget);
      expect(find.text('City'), findsOneWidget);
      expect(find.text('Experience'), findsOneWidget);
      expect(find.text('Company size'), findsOneWidget);

      expect(_salaryText(tester), '1650000');
      expect(_heroBadge(tester).indicator, MarketSalaryIndicator.marketRange);

      final Finder barFinder = find.byKey(const Key('salary-comparison-bar'));
      expect(barFinder, findsOneWidget);
      for (final MarketSalaryIndicator indicator
          in MarketSalaryIndicator.values) {
        // Labelled once on the 3-zone bar and once on its indicator tile.
        expect(
          find.descendant(
            of: barFinder,
            matching: find.text(indicator.label),
          ),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: find.byKey(const Key('salary-comparison-indicator-below')),
          matching: find.text('Below market'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('salary-comparison-indicator-market')),
          matching: find.text('Market range'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('salary-comparison-indicator-above')),
          matching: find.text('Above market'),
        ),
        findsOneWidget,
      );

      const Key marketTile = Key('salary-comparison-indicator-market');
      expect(
        _indicatorVariant(tester, marketTile),
        AppCardVariant.accent,
      );
      expect(
        _indicatorVariant(
            tester, const Key('salary-comparison-indicator-below')),
        AppCardVariant.outlined,
      );
      expect(
        _indicatorVariant(
            tester, const Key('salary-comparison-indicator-above')),
        AppCardVariant.outlined,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'salary input switches between below-market, market-range and above-market labels',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const SalaryComparisonScreen()));
      await tester.pumpAndSettle();

      const Key belowKey = Key('salary-comparison-indicator-below');
      const Key marketKey = Key('salary-comparison-indicator-market');
      const Key aboveKey = Key('salary-comparison-indicator-above');

      await _enterSalary(tester, '900000');
      expect(_heroBadge(tester).indicator, MarketSalaryIndicator.belowMarket);
      expect(_indicatorVariant(tester, belowKey), AppCardVariant.accent);
      expect(_indicatorVariant(tester, marketKey), AppCardVariant.outlined);
      expect(_indicatorVariant(tester, aboveKey), AppCardVariant.outlined);
      expect(find.textContaining('below the'), findsWidgets);
      expect(tester.takeException(), isNull);

      await _enterSalary(tester, '1650000');
      expect(_heroBadge(tester).indicator, MarketSalaryIndicator.marketRange);
      expect(_indicatorVariant(tester, marketKey), AppCardVariant.accent);
      expect(_indicatorVariant(tester, belowKey), AppCardVariant.outlined);
      expect(_indicatorVariant(tester, aboveKey), AppCardVariant.outlined);
      expect(find.textContaining('Inside the'), findsWidgets);
      expect(tester.takeException(), isNull);

      await _enterSalary(tester, '2500000');
      expect(_heroBadge(tester).indicator, MarketSalaryIndicator.aboveMarket);
      expect(_indicatorVariant(tester, aboveKey), AppCardVariant.accent);
      expect(_indicatorVariant(tester, marketKey), AppCardVariant.outlined);
      expect(find.textContaining('above the'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('validates invalid salary input and retains last valid preview',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const SalaryComparisonScreen()));
      await tester.pumpAndSettle();

      final String initialHeroAmount = tester
          .widget<Text>(
              find.byKey(const Key('salary-comparison-salary-amount')))
          .data!;

      Future<void> expectError(String input, String message) async {
        await _enterSalary(tester, input);
        expect(find.text(message), findsOneWidget, reason: 'input "$input"');
        final String heroAmount = tester
            .widget<Text>(
              find.byKey(const Key('salary-comparison-salary-amount')),
            )
            .data!;
        expect(heroAmount, initialHeroAmount);
        expect(tester.takeException(), isNull);
      }

      await expectError('', BenchmarkFormValidators.salaryRequiredMessage);
      await expectError('abc', BenchmarkFormValidators.salaryInvalidMessage);
      await expectError('0', BenchmarkFormValidators.salaryNotPositiveMessage);
      await expectError(
        '1000000000',
        BenchmarkFormValidators.salaryTooLargeMessage,
      );

      await _enterSalary(tester, '1750000');
      expect(
        find.text(BenchmarkFormValidators.salaryRequiredMessage),
        findsNothing,
      );
      expect(
        find.text(BenchmarkFormValidators.salaryInvalidMessage),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('sample buttons fill each band and Reset restores defaults',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const SalaryComparisonScreen()));
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('salary-comparison-sample-low')),
      );
      expect(_salaryText(tester), '960000');
      expect(_heroBadge(tester).indicator, MarketSalaryIndicator.belowMarket);

      await _tapVisible(
        tester,
        find.byKey(const Key('salary-comparison-sample-high')),
      );
      expect(_salaryText(tester), '2640000');
      expect(_heroBadge(tester).indicator, MarketSalaryIndicator.aboveMarket);

      await _enterSalary(tester, '');
      expect(
        find.text(BenchmarkFormValidators.salaryRequiredMessage),
        findsOneWidget,
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('salary-comparison-reset-button')),
      );
      expect(_salaryText(tester), '1650000');
      expect(_heroBadge(tester).indicator, MarketSalaryIndicator.marketRange);
      expect(
        find.text(BenchmarkFormValidators.salaryRequiredMessage),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('initialSalary pre-fills entered salary from outside',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const SalaryComparisonScreen(initialSalary: 950000)),
      );
      await tester.pumpAndSettle();
      expect(_salaryText(tester), '950000');
      expect(_heroBadge(tester).indicator, MarketSalaryIndicator.belowMarket);
    });
  });

  group('SalaryComparisonScreen multi-range comparisons and currency', () {
    testWidgets(
        'dimension selector shows role, city, experience and size ranges',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const SalaryComparisonScreen()));
      await tester.pumpAndSettle();

      // Default: job roles (3 rows).
      expect(
        find.byKey(const Key('salary-comparison-row-role-flutter')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('salary-comparison-row-role-backend')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('salary-comparison-row-role-designer')),
        findsOneWidget,
      );

      await _selectDropdown(
        tester,
        const Key('salary-comparison-dimension-dropdown'),
        SalaryComparisonDimension.city.label,
      );
      for (final Location location in sampleLocations) {
        expect(
          find.byKey(Key('salary-comparison-row-${location.id}')),
          findsOneWidget,
        );
      }
      // London row's SalaryRangeBar is converted to INR.
      final Finder londonBar = find.descendant(
        of: find.byKey(Key('salary-comparison-row-${sampleLondon.id}')),
        matching: find.byType(SalaryRangeBar),
      );
      final SalaryRangeBar bar = tester.widget<SalaryRangeBar>(londonBar.first);
      expect(bar.range.currency, 'INR');
      expect(bar.markerValue, 1650000);
      expect(tester.takeException(), isNull);

      await _selectDropdown(
        tester,
        const Key('salary-comparison-dimension-dropdown'),
        SalaryComparisonDimension.experience.label,
      );
      for (final ExperienceRange exp in sampleExperienceRanges) {
        expect(
          find.byKey(Key('salary-comparison-row-exp-${exp.minYears}')),
          findsOneWidget,
        );
      }

      await _selectDropdown(
        tester,
        const Key('salary-comparison-dimension-dropdown'),
        SalaryComparisonDimension.companySize.label,
      );
      for (final CompanySize size in sampleCompanySizes) {
        expect(
          find.byKey(Key('salary-comparison-row-${size.id}')),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'tapping a comparison row applies that segment and city FX conversion works',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const SalaryComparisonScreen()));
      await tester.pumpAndSettle();

      // Tap Backend row -> primary segment becomes Senior Backend Engineer.
      await _tapVisible(
        tester,
        find.byKey(const Key('salary-comparison-row-role-backend')),
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('salary-comparison-role-dropdown')),
          matching: find.text(sampleBackendRole.title),
        ),
        findsWidgets,
      );
      expect(
        find.textContaining('Senior Backend Engineer'),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);

      // Change city to London -> pay converted to GBP at offline FX.
      await _selectDropdown(
        tester,
        const Key('salary-comparison-location-dropdown'),
        sampleLondon.city,
      );
      final double expectedGbp = MarketBenchmark.convert(1650000, 'INR', 'GBP');
      expect(_salaryText(tester), expectedGbp.round().toString());
      expect(find.text('Your salary · GBP'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SalaryComparisonScreen navigation integration', () {
    testWidgets(
        'opens from BenchmarkScreen pre-filled with user-entered salary',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const Scaffold(body: BenchmarkScreen())));
      await tester.pumpAndSettle();

      await _enterBenchmarkSalary(tester, '2400000');
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-salary-ranges-button')),
      );

      expect(find.byType(SalaryComparisonScreen), findsOneWidget);
      expect(_salaryText(tester), '2400000');
      expect(_heroBadge(tester).indicator, MarketSalaryIndicator.aboveMarket);
      expect(tester.takeException(), isNull);

      // Pop back to Benchmark via AppBar back button.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SalaryComparisonScreen), findsNothing);
      expect(find.byType(BenchmarkScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'opens from CompareScreen pre-filled with Offer A salary and from shell',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const Scaffold(body: CompareScreen())));
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('compare-salary-ranges-button')),
      );
      expect(find.byType(SalaryComparisonScreen), findsOneWidget);
      expect(_salaryText(tester), '1520000');
      expect(_heroBadge(tester).indicator, MarketSalaryIndicator.marketRange);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(CompareScreen), findsOneWidget);

      // Also reachable inside the five-tab shell without adding a tab.
      await tester.pumpWidget(
        _wrap(
          const MainNavigationScreen(
            initialIndex: MainNavigationScreen.benchmarkIndex,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(MainNavigationScreen.navItems, hasLength(5));

      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-salary-ranges-button')),
      );
      expect(find.byType(SalaryComparisonScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(BenchmarkScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'embedded mode omits Scaffold and AppTopBar and offer CTA invokes callback',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      int offerTaps = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SalaryComparisonScreen(
              embedded: true,
              onOpenOfferComparison: () => offerTaps++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(AppTopBar), findsNothing);

      await _tapVisible(
        tester,
        find.byKey(const Key('salary-comparison-offer-compare-button')),
      );
      expect(offerTaps, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('SalaryComparisonScreen theming and responsiveness', () {
    testWidgets(
        'dark theme keeps hero amounts and details white and badges distinct',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const SalaryComparisonScreen(), theme: AppTheme.dark),
      );
      await tester.pumpAndSettle();

      final Text amount = tester.widget<Text>(
        find.byKey(const Key('salary-comparison-salary-amount')),
      );
      final Text detail = tester.widget<Text>(
        find.byKey(const Key('salary-comparison-hero-detail')),
      );
      expect(amount.style?.color, AppColors.white);
      expect(detail.style?.color, AppColors.white);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'zero overflow across phone, landscape, tablet and desktop in light and dark',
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
            _wrap(const SalaryComparisonScreen(), theme: theme),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'initial $size');

          await _tapVisible(
            tester,
            find.byKey(const Key('salary-comparison-sample-low')),
          );
          expect(
              _heroBadge(tester).indicator, MarketSalaryIndicator.belowMarket);
          expect(tester.takeException(), isNull, reason: 'low $size');

          await _tapVisible(
            tester,
            find.byKey(const Key('salary-comparison-sample-mid')),
          );
          expect(
              _heroBadge(tester).indicator, MarketSalaryIndicator.marketRange);
          expect(tester.takeException(), isNull, reason: 'mid $size');

          await _tapVisible(
            tester,
            find.byKey(const Key('salary-comparison-sample-high')),
          );
          expect(
              _heroBadge(tester).indicator, MarketSalaryIndicator.aboveMarket);
          expect(tester.takeException(), isNull, reason: 'high $size');

          await _selectDropdown(
            tester,
            const Key('salary-comparison-dimension-dropdown'),
            SalaryComparisonDimension.companySize.label,
          );
          expect(tester.takeException(), isNull, reason: 'sizes $size');

          await _enterSalary(tester, 'bad');
          expect(
            find.text(BenchmarkFormValidators.salaryInvalidMessage),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull, reason: 'invalid $size');
        }
      }
    });
  });
}

Future<void> _enterBenchmarkSalary(WidgetTester tester, String text) async {
  await _settleSnackbars(tester);
  final Finder fieldFinder = find.byKey(const Key('benchmark-salary-field'));
  await tester.ensureVisible(fieldFinder);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.descendant(of: fieldFinder, matching: find.byType(EditableText)),
    text,
  );
  await tester.pumpAndSettle();
}
