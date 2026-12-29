import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/benchmark_screen.dart';
import 'package:salary_scope/screens/main_navigation_screen.dart';
import 'package:salary_scope/screens/salary_comparison_screen.dart';
import 'package:salary_scope/screens/salary_distribution_screen.dart';
import 'package:salary_scope/screens/trends_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/utils/market_benchmark.dart';
import 'package:salary_scope/utils/salary_distribution.dart';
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

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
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

Text _textByKey(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key));

double _barHeight(WidgetTester tester, String pointId, String metricName) {
  final Size size = tester.getSize(
    find.byKey(Key('salary-dist-bar-$pointId-$metricName')),
  );
  return size.height;
}

SalaryDistributionPoint _samplePoint({
  String id = 'g1',
  String label = '3–5 years',
  double min = 1200000,
  double average = 1700000,
  double max = 2200000,
  String? shortLabel,
  String currency = 'INR',
  String? nativeCurrency,
}) {
  return SalaryDistributionPoint(
    id: id,
    label: label,
    min: min,
    average: average,
    max: max,
    shortLabel: shortLabel,
    currency: currency,
    nativeCurrency: nativeCurrency,
    sampleSize: 148,
  );
}

void main() {
  group('Salary distribution math & sample data (pure)', () {
    test('metric labels name Minimum, Average and Maximum explicitly', () {
      expect(SalaryDistributionMetric.values.length, 3);
      expect(
        SalaryDistributionMetric.values
            .map((SalaryDistributionMetric m) => m.label)
            .toList(),
        <String>['Minimum', 'Average', 'Maximum'],
      );
      expect(
        SalaryDistributionMetric.values
            .map((SalaryDistributionMetric m) => m.shortLabel)
            .toList(),
        <String>['Min', 'Avg', 'Max'],
      );
    });

    test('uses SalaryRange.average (min+max)/2 rather than median', () {
      final SalaryDistributionPoint point = SalaryDistributionData.fromRange(
        id: 'inr',
        label: 'Bengaluru',
        range: sampleInrRange,
      );
      expect(point.min, 1200000);
      expect(point.max, 2200000);
      expect(point.average, 1700000);
      expect(point.average, sampleInrRange.average);
      expect(point.average, isNot(sampleInrRange.median));
      expect(point.currency, 'INR');
      expect(point.nativeCurrency, 'INR');
      expect(point.wasConverted, isFalse);
      expect(point.sampleSize, 148);
      expect(point.valueFor(SalaryDistributionMetric.minimum), 1200000);
      expect(point.valueFor(SalaryDistributionMetric.average), 1700000);
      expect(point.valueFor(SalaryDistributionMetric.maximum), 2200000);
    });

    test('point factory clamps negative, inverted and out-of-range inputs', () {
      final SalaryDistributionPoint inverted = SalaryDistributionPoint(
        id: 'x',
        label: 'X',
        min: 200,
        average: 999,
        max: 100,
      );
      expect(inverted.min, 200);
      expect(inverted.max, 200);
      expect(inverted.average, 200);

      final SalaryDistributionPoint negative = SalaryDistributionPoint(
        id: 'n',
        label: 'N',
        min: -50,
        average: -10,
        max: 80,
        currency: 'usd',
      );
      expect(negative.min, 0);
      expect(negative.average, 0);
      expect(negative.max, 80);
      expect(negative.currency, 'USD');
      expect(negative.nativeCurrency, 'USD');

      final SalaryDistributionPoint nonFinite = SalaryDistributionPoint(
        id: 'f',
        label: 'F',
        min: double.nan,
        average: double.infinity,
        max: double.nan,
      );
      expect(nonFinite.min.isFinite, isTrue);
      expect(nonFinite.average.isFinite, isTrue);
      expect(nonFinite.max.isFinite, isTrue);
    });

    test('compact and semantic summaries use chart currency override', () {
      final SalaryDistributionPoint point = _samplePoint(currency: 'INR');
      expect(point.semanticSummary, contains('Minimum'));
      expect(point.semanticSummary, contains('Average'));
      expect(point.semanticSummary, contains('Maximum'));
      expect(point.semanticSummaryIn('USD'), contains('\$'));
      expect(point.compactSummaryIn('USD'), startsWith('Min \$'));
      expect(point.axisLabel, '3–5 years');
      expect(
        _samplePoint(shortLabel: 'Mid').axisLabel,
        'Mid',
      );
    });

    test('dataset aggregates minimum, mean average and maximum correctly', () {
      final SalaryDistributionDataset dataset = SalaryDistributionDataset(
        points: <SalaryDistributionPoint>[
          _samplePoint(id: 'a', min: 100, average: 150, max: 200),
          _samplePoint(id: 'b', min: 50, average: 250, max: 500),
        ],
      );
      expect(dataset.isEmpty, isFalse);
      expect(dataset.minimum, 50);
      expect(dataset.average, 200);
      expect(dataset.maximum, 500);
      expect(dataset.valueFor(SalaryDistributionMetric.minimum), 50);
      expect(dataset.valueFor(SalaryDistributionMetric.average), 200);
      expect(dataset.valueFor(SalaryDistributionMetric.maximum), 500);
      expect(dataset.axisMax, greaterThanOrEqualTo(500));

      final SalaryDistributionDataset empty = SalaryDistributionDataset(
        points: const <SalaryDistributionPoint>[],
      );
      expect(empty.isEmpty, isTrue);
      expect(empty.minimum, 0);
      expect(empty.average, 0);
      expect(empty.maximum, 0);
      expect(empty.axisMax, 1);
    });

    test('niceAxisMax and fraction handle bounds and edge cases', () {
      expect(SalaryDistributionScale.niceAxisMax(0), 1);
      expect(SalaryDistributionScale.niceAxisMax(-10), 1);
      expect(SalaryDistributionScale.niceAxisMax(double.nan), 1);
      expect(SalaryDistributionScale.niceAxisMax(double.infinity), 1);
      expect(SalaryDistributionScale.niceAxisMax(1000000), 1000000);
      expect(SalaryDistributionScale.niceAxisMax(2200000), 2500000);
      expect(SalaryDistributionScale.niceAxisMax(9000000), 10000000);

      expect(SalaryDistributionScale.fraction(50, 100), 0.5);
      expect(SalaryDistributionScale.fraction(-10, 100), 0);
      expect(SalaryDistributionScale.fraction(500, 100), 1);
      expect(SalaryDistributionScale.fraction(10, 0), 0);
      expect(SalaryDistributionScale.fraction(double.nan, 100), 0);

      final SalaryDistributionPoint point = _samplePoint();
      expect(
        SalaryDistributionScale.barFraction(
          point,
          SalaryDistributionMetric.minimum,
          2200000,
        ),
        closeTo(1200000 / 2200000, 1e-9),
      );
    });

    test('offline FX conversion converts min, average and max consistently',
        () {
      final SalaryDistributionPoint usd = SalaryDistributionData.fromRange(
        id: 'usd',
        label: 'USD view',
        range: sampleInrRange,
        targetCurrency: 'USD',
      );
      expect(usd.currency, 'USD');
      expect(usd.nativeCurrency, 'INR');
      expect(usd.wasConverted, isTrue);
      expect(usd.min, closeTo(1200000 / 84, 1e-6));
      expect(usd.average, closeTo(1700000 / 84, 1e-6));
      expect(usd.max, closeTo(2200000 / 84, 1e-6));
      expect(usd.sampleSize, 148);

      // GBP -> INR uses fixed offline unitsPerUsd (1 USD = 84 INR, 0.8 GBP).
      final SalaryRange gbpRange = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleLondon,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );
      final SalaryDistributionPoint gbpInInr = SalaryDistributionData.fromRange(
        id: 'lon',
        label: 'London in INR',
        range: gbpRange,
        targetCurrency: 'INR',
      );
      expect(gbpInInr.nativeCurrency, 'GBP');
      expect(gbpInInr.currency, 'INR');
      expect(gbpInInr.min, closeTo(gbpRange.min * 105, 1e-6));
      expect(gbpInInr.average, closeTo(gbpRange.average * 105, 1e-6));
      expect(gbpInInr.max, closeTo(gbpRange.max * 105, 1e-6));
    });

    test('datasetFor builds all four dimensions from sample lists', () {
      const JobRole role = sampleFlutterRole;
      const Location location = sampleBengaluru;
      const ExperienceRange exp = sampleMidExperience;
      const CompanySize size = sampleLarge;

      final SalaryDistributionDataset byExp = SalaryDistributionData.datasetFor(
        dimension: SalaryDistributionDimension.experience,
        role: role,
        location: location,
        experience: exp,
        companySize: size,
      );
      expect(byExp.points.length, sampleExperienceRanges.length);
      expect(byExp.currency, 'INR');
      final SalaryRange midRange = MarketBenchmark.rangeFor(
        role: role,
        location: location,
        experience: exp,
        companySize: size,
      );
      expect(byExp.points[1].min, midRange.min);
      expect(byExp.points[1].average, midRange.average);
      expect(byExp.points[1].max, midRange.max);
      expect(byExp.points[1].average, isNot(midRange.median));
      for (int i = 1; i < byExp.points.length; i++) {
        expect(byExp.points[i].max, greaterThan(byExp.points[i - 1].max));
      }

      final SalaryDistributionDataset bySize =
          SalaryDistributionData.datasetFor(
        dimension: SalaryDistributionDimension.companySize,
        role: role,
        location: location,
        experience: exp,
        companySize: size,
      );
      expect(bySize.points.length, sampleCompanySizes.length);
      expect(bySize.points.first.label, sampleStartup.label);

      final SalaryDistributionDataset byRole =
          SalaryDistributionData.datasetFor(
        dimension: SalaryDistributionDimension.role,
        role: role,
        location: location,
        experience: exp,
        companySize: size,
      );
      expect(byRole.points.length, sampleJobRoles.length);
      expect(byRole.points[0].axisLabel, 'Flutter');
      expect(byRole.points[1].axisLabel, 'Backend');
      expect(byRole.points[2].axisLabel, 'Design');

      // Cities convert every range into the selected location's currency.
      final SalaryDistributionDataset byCityInInr =
          SalaryDistributionData.datasetFor(
        dimension: SalaryDistributionDimension.city,
        role: role,
        location: sampleBengaluru,
        experience: exp,
        companySize: size,
      );
      expect(byCityInInr.points.length, sampleLocations.length);
      expect(byCityInInr.currency, 'INR');
      expect(byCityInInr.points[0].wasConverted, isFalse);
      expect(byCityInInr.points[1].wasConverted, isTrue);
      expect(byCityInInr.points[2].wasConverted, isTrue);

      final SalaryDistributionDataset byCityInGbp =
          SalaryDistributionData.datasetFor(
        dimension: SalaryDistributionDimension.city,
        role: role,
        location: sampleLondon,
        experience: exp,
        companySize: size,
      );
      expect(byCityInGbp.currency, 'GBP');
      expect(byCityInGbp.points[0].currency, 'GBP');
      expect(byCityInGbp.points[1].wasConverted, isFalse);
      for (final SalaryDistributionPoint p in byCityInGbp.points) {
        expect(p.min, lessThan(p.average));
        expect(p.average, lessThan(p.max));
      }

      final SalaryDistributionDataset defaults =
          SalaryDistributionData.defaultDataset();
      expect(defaults.currency, 'INR');
      expect(defaults.points.length, sampleExperienceRanges.length);
    });
  });

  group('SalaryDistributionBarChart widget', () {
    testWidgets('renders legend, min/avg/max bars, tooltips and detail strip',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(800, 800));
      final List<SalaryDistributionPoint> points = _staticPoints;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: AppCard(
                child: SalaryDistributionBarChart(
                  points: _staticPoints,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Minimum'), findsWidgets);
      expect(find.text('Average'), findsWidgets);
      expect(find.text('Maximum'), findsWidgets);
      expect(points.length, 4);

      for (final String id in <String>['exp-0', 'exp-3', 'exp-6', 'exp-11']) {
        final double hMin = _barHeight(tester, id, 'minimum');
        final double hAvg = _barHeight(tester, id, 'average');
        final double hMax = _barHeight(tester, id, 'maximum');
        expect(hMin, lessThan(hAvg));
        expect(hAvg, lessThan(hMax));
        expect(hMin, greaterThan(0));
        expect(
          find.byKey(Key('salary-dist-group-$id')),
          findsOneWidget,
        );
      }

      // Default detail strip shows first group's min/avg/max compact values.
      final SalaryDistributionPoint first = points.first;
      expect(
        _textByKey(
          tester,
          const Key('salary-dist-detail-value-minimum'),
        ).data,
        CurrencyFormatter.compact(first.min, 'INR'),
      );
      expect(
        _textByKey(
          tester,
          const Key('salary-dist-detail-value-average'),
        ).data,
        CurrencyFormatter.compact(first.average, 'INR'),
      );
      expect(
        _textByKey(
          tester,
          const Key('salary-dist-detail-value-maximum'),
        ).data,
        CurrencyFormatter.compact(first.max, 'INR'),
      );

      // Semantics label names all three statistics on each group.
      final Semantics semantics = tester.widget<Semantics>(
        find
            .ancestor(
              of: find.byKey(const Key('salary-dist-group-exp-0')),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.label, contains('Minimum'));
      expect(semantics.properties.label, contains('Average'));
      expect(semantics.properties.label, contains('Maximum'));

      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping a group selects it and notifies onPointSelected',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(800, 800));
      SalaryDistributionPoint? selected;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: AppCard(
                child: SalaryDistributionBarChart(
                  points: _staticPoints,
                  onPointSelected: (SalaryDistributionPoint p) => selected = p,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('salary-dist-group-exp-11')),
      );
      expect(selected, isNotNull);
      expect(selected!.id, 'exp-11');
      expect(
        _textByKey(
          tester,
          const Key('salary-dist-detail-value-maximum'),
        ).data,
        CurrencyFormatter.compact(selected!.max, 'INR'),
      );

      // Updating selectedPointId externally moves the selected detail strip.
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: AppCard(
                child: SalaryDistributionBarChart(
                  points: _staticPoints,
                  selectedPointId: 'exp-6',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _textByKey(
          tester,
          const Key('salary-dist-detail-value-minimum'),
        ).data,
        CurrencyFormatter.compact(_staticPoints[2].min, 'INR'),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('legend chips toggle series and Show all restores them',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(800, 800));
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: AppCard(
                child: SalaryDistributionBarChart(
                  points: _staticPoints,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('salary-dist-legend-maximum')),
      );
      expect(
        find.byKey(const Key('salary-dist-bar-exp-0-maximum')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('salary-dist-bar-exp-0-minimum')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('salary-dist-show-all')), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const Key('salary-dist-legend-minimum')),
      );
      expect(
        find.byKey(const Key('salary-dist-bar-exp-0-minimum')),
        findsNothing,
      );

      // Last remaining series (Average) cannot be toggled off.
      await _tapVisible(
        tester,
        find.byKey(const Key('salary-dist-legend-average')),
      );
      expect(
        find.byKey(const Key('salary-dist-bar-exp-0-average')),
        findsOneWidget,
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('salary-dist-show-all')),
      );
      for (final String metric in <String>[
        'minimum',
        'average',
        'maximum',
      ]) {
        expect(
          find.byKey(Key('salary-dist-bar-exp-0-$metric')),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty points shows empty state and onDark works on hero card',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(360, 640));
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: <Widget>[
                  const AppCard(
                    child: SalaryDistributionBarChart(
                        points: <SalaryDistributionPoint>[]),
                  ),
                  AppCard.hero(
                    child: SalaryDistributionBarChart(
                      points: _staticPoints,
                      onDark: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('salary-dist-empty')), findsOneWidget);
      expect(find.byKey(const Key('salary-dist-group-exp-0')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SalaryRangeDistributionChart widget', () {
    testWidgets(
        'renders min/avg/max values, painter fractions and reference line',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(800, 900));
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: AppCard(
                child: SalaryRangeDistributionChart(
                  points: _staticPoints,
                  referenceSalary: 1800000,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Min–max band'), findsOneWidget);
      expect(find.text('Average marker'), findsOneWidget);
      expect(find.text('Reference salary'), findsOneWidget);

      for (final SalaryDistributionPoint point in _staticPoints) {
        expect(
          _textByKey(
            tester,
            Key('salary-range-dist-${point.id}-minimum'),
          ).data,
          CurrencyFormatter.compact(point.min, 'INR'),
        );
        expect(
          _textByKey(
            tester,
            Key('salary-range-dist-${point.id}-average'),
          ).data,
          CurrencyFormatter.compact(point.average, 'INR'),
        );
        expect(
          _textByKey(
            tester,
            Key('salary-range-dist-${point.id}-maximum'),
          ).data,
          CurrencyFormatter.compact(point.max, 'INR'),
        );
      }

      final CustomPaint canvas = tester.widget<CustomPaint>(
        find.byKey(const Key('salary-range-dist-canvas-exp-3')),
      );
      final SalaryRangeBandPainter painter =
          canvas.painter! as SalaryRangeBandPainter;
      final double maxAcrossPoints = _staticPoints
          .map((SalaryDistributionPoint p) => p.max)
          .fold<double>(0, (double a, double b) => a > b ? a : b);
      final double expectedAxisMax =
          SalaryDistributionScale.niceAxisMax(maxAcrossPoints);
      expect(
        painter.minFraction,
        closeTo(1200000 / expectedAxisMax, 1e-9),
      );
      expect(
        painter.averageFraction,
        closeTo(1700000 / expectedAxisMax, 1e-9),
      );
      expect(
        painter.maxFraction,
        closeTo(2200000 / expectedAxisMax, 1e-9),
      );
      expect(
        painter.referenceFraction,
        closeTo(1800000 / expectedAxisMax, 1e-9),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('reference line can be hidden and rows report taps + FX labels',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(800, 900));
      final SalaryDistributionDataset cityData =
          SalaryDistributionData.datasetFor(
        dimension: SalaryDistributionDimension.city,
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );
      SalaryDistributionPoint? tapped;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: AppCard(
                child: SalaryRangeDistributionChart(
                  points: cityData.points,
                  currencyCode: 'INR',
                  showReferenceSalary: false,
                  referenceSalary: 1500000,
                  onPointSelected: (SalaryDistributionPoint p) => tapped = p,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reference salary'), findsNothing);
      expect(find.text('GBP → INR'), findsOneWidget);
      expect(find.text('USD → INR'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(Key('salary-range-dist-row-${cityData.points[1].id}')),
      );
      expect(tapped, isNotNull);
      expect(tapped!.id, cityData.points[1].id);

      final CustomPaint canvas = tester.widget<CustomPaint>(
        find.byKey(Key('salary-range-dist-canvas-${cityData.points[1].id}')),
      );
      final SalaryRangeBandPainter painter =
          canvas.painter! as SalaryRangeBandPainter;
      expect(painter.referenceFraction, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty points shows empty state', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: SalaryRangeDistributionChart(
              points: <SalaryDistributionPoint>[],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('salary-range-dist-empty')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SalaryDistributionScreen', () {
    testWidgets('shows min/average/max hero, both charts and dataset summaries',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(1000, 900));
      await tester.pumpWidget(
        _wrap(const SalaryDistributionScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppTopBar), findsOneWidget);
      expect(find.byType(SalaryDistributionBarChart), findsOneWidget);
      expect(find.byType(SalaryRangeDistributionChart), findsOneWidget);

      expect(
        _textByKey(tester, const Key('distribution-hero-minimum')).data,
        CurrencyFormatter.full(sampleInrRange.min, 'INR'),
      );
      expect(
        _textByKey(tester, const Key('distribution-hero-average')).data,
        CurrencyFormatter.full(sampleInrRange.average, 'INR'),
      );
      expect(
        _textByKey(tester, const Key('distribution-hero-maximum')).data,
        CurrencyFormatter.full(sampleInrRange.max, 'INR'),
      );

      // Explicit Average label present (not only Median).
      expect(find.text('Average'), findsWidgets);
      expect(find.text('Minimum'), findsWidgets);
      expect(find.text('Maximum'), findsWidgets);

      // Single-currency default dimension (experience) has no FX note.
      expect(find.byKey(const Key('distribution-fx-note')), findsNothing);

      // Overall chips exist and show non-empty compact values.
      expect(
        _textByKey(tester, const Key('distribution-overall-minimum')).data,
        isNotEmpty,
      );
      expect(
        _textByKey(tester, const Key('distribution-overall-average')).data,
        isNotEmpty,
      );
      expect(
        _textByKey(tester, const Key('distribution-overall-maximum')).data,
        isNotEmpty,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('segment filters, dimension selector and reset update charts',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(1000, 900));
      await tester.pumpWidget(
        _wrap(const SalaryDistributionScreen()),
      );
      await tester.pumpAndSettle();

      // Switch role to Senior Backend Engineer.
      await _selectDropdown(
        tester,
        const Key('distribution-role-dropdown'),
        sampleBackendRole.title,
      );
      final SalaryRange backendRange = MarketBenchmark.rangeFor(
        role: sampleBackendRole,
        location: sampleBengaluru,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );
      expect(
        _textByKey(tester, const Key('distribution-hero-average')).data,
        CurrencyFormatter.full(backendRange.average, 'INR'),
      );

      // Switch city to London -> GBP currency in hero values.
      await _selectDropdown(
        tester,
        const Key('distribution-location-dropdown'),
        'London',
      );
      final SalaryRange londonRange = MarketBenchmark.rangeFor(
        role: sampleBackendRole,
        location: sampleLondon,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );
      expect(londonRange.currency, 'GBP');
      expect(
        _textByKey(tester, const Key('distribution-hero-maximum')).data,
        CurrencyFormatter.full(londonRange.max, 'GBP'),
      );

      // Change experience and company size -> hero updates.
      await _selectDropdown(
        tester,
        const Key('distribution-experience-dropdown'),
        sampleSeniorExperience.displayName,
      );
      await _selectDropdown(
        tester,
        const Key('distribution-size-dropdown'),
        sampleStartup.label,
      );
      final SalaryRange customRange = MarketBenchmark.rangeFor(
        role: sampleBackendRole,
        location: sampleLondon,
        experience: sampleSeniorExperience,
        companySize: sampleStartup,
      );
      expect(
        _textByKey(tester, const Key('distribution-hero-minimum')).data,
        CurrencyFormatter.full(customRange.min, 'GBP'),
      );

      // Switch dimension to Cities -> cross-currency FX note appears.
      await _selectDropdown(
        tester,
        const Key('distribution-dimension-dropdown'),
        SalaryDistributionDimension.city.label,
      );
      expect(find.byKey(const Key('distribution-fx-note')), findsOneWidget);
      SalaryDistributionBarChart barChart =
          tester.widget<SalaryDistributionBarChart>(
        find.byKey(const Key('salary-distribution-bar-chart')),
      );
      expect(barChart.points.length, sampleLocations.length);
      expect(barChart.currencyCode, 'GBP');

      // Switch dimension to Job roles -> 3 groups.
      await _selectDropdown(
        tester,
        const Key('distribution-dimension-dropdown'),
        SalaryDistributionDimension.role.label,
      );
      barChart = tester.widget<SalaryDistributionBarChart>(
        find.byKey(const Key('salary-distribution-bar-chart')),
      );
      expect(barChart.points.length, sampleJobRoles.length);

      // Reset restores defaults and re-syncs dropdown labels.
      await _tapVisible(
        tester,
        find.byKey(const Key('distribution-reset-button')),
      );
      expect(
        _textByKey(tester, const Key('distribution-hero-minimum')).data,
        CurrencyFormatter.full(sampleInrRange.min, 'INR'),
      );
      expect(
        _textByKey(tester, const Key('distribution-hero-average')).data,
        CurrencyFormatter.full(sampleInrRange.average, 'INR'),
      );
      barChart = tester.widget<SalaryDistributionBarChart>(
        find.byKey(const Key('salary-distribution-bar-chart')),
      );
      expect(barChart.points.length, sampleExperienceRanges.length);
      expect(
        find.descendant(
          of: find.byKey(const Key('distribution-role-dropdown')),
          matching: find.text(sampleFlutterRole.title),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('distribution-location-dropdown')),
          matching: find.text('Bengaluru'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('distribution-fx-note')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('initial constructor params and reference salary are honored',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(900, 900));
      await tester.pumpWidget(
        _wrap(
          const SalaryDistributionScreen(
            initialRole: sampleDesignerRole,
            initialLocation: sampleRemoteGlobal,
            initialExperience: sampleEntryExperience,
            initialCompanySize: sampleEnterprise,
            initialDimension: SalaryDistributionDimension.companySize,
            initialReferenceSalary: 90000,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final SalaryRange expected = MarketBenchmark.rangeFor(
        role: sampleDesignerRole,
        location: sampleRemoteGlobal,
        experience: sampleEntryExperience,
        companySize: sampleEnterprise,
      );
      expect(expected.currency, 'USD');
      expect(
        _textByKey(tester, const Key('distribution-hero-minimum')).data,
        CurrencyFormatter.full(expected.min, 'USD'),
      );
      final SalaryRangeDistributionChart rangeChart =
          tester.widget<SalaryRangeDistributionChart>(
        find.byKey(const Key('salary-range-distribution-chart')),
      );
      expect(rangeChart.referenceSalary, 90000);
      expect(rangeChart.points.length, sampleCompanySizes.length);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'compare CTA pushes SalaryComparisonScreen with segment average',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(1000, 900));
      await tester.pumpWidget(
        _wrap(const SalaryDistributionScreen()),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('distribution-compare-salary-button')),
      );
      expect(find.byType(SalaryComparisonScreen), findsOneWidget);
      final SalaryComparisonScreen pushed =
          tester.widget<SalaryComparisonScreen>(
        find.byType(SalaryComparisonScreen),
      );
      expect(pushed.initialSalary, sampleInrRange.average);
      expect(pushed.initialRole, sampleFlutterRole);
      expect(pushed.initialLocation, sampleBengaluru);
      expect(tester.takeException(), isNull);

      Navigator.of(tester.element(find.byType(SalaryComparisonScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(SalaryDistributionScreen), findsOneWidget);
    });

    testWidgets('onOpenSalaryComparison hook and embedded mode work',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(800, 800));
      int hookCalls = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SalaryDistributionScreen(
              embedded: true,
              onOpenSalaryComparison: () => hookCalls++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppTopBar), findsNothing);
      expect(find.byType(Scaffold), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const Key('distribution-compare-salary-button')),
      );
      expect(hookCalls, 1);
      expect(find.byType(SalaryComparisonScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('M13 app integration (M10 shell, Trends and Benchmark preserved)', () {
    testWidgets('TrendsScreen previews distribution and pushes full screen',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(900, 900));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: TrendsScreen())),
      );
      await tester.pumpAndSettle();

      // M13 preview exists alongside the single canonical TrendBarChart.
      expect(find.byType(TrendBarChart), findsOneWidget);
      expect(find.byType(SalaryDistributionBarChart), findsOneWidget);
      expect(
        find.byKey(const Key('trends-salary-distribution-chart')),
        findsOneWidget,
      );

      // Change Trends location to London so pushed screen inherits it.
      await _selectDropdown(
        tester,
        const Key('trends-location-dropdown'),
        'London',
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('trends-salary-distribution-button')),
      );
      expect(find.byType(SalaryDistributionScreen), findsOneWidget);
      final SalaryDistributionScreen pushed =
          tester.widget<SalaryDistributionScreen>(
        find.byType(SalaryDistributionScreen),
      );
      expect(pushed.initialLocation.city, 'London');
      expect(pushed.initialRole, sampleFlutterRole);

      // London native currency GBP in the pushed hero summary.
      final SalaryRange londonMid = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleLondon,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );
      expect(
        _textByKey(tester, const Key('distribution-hero-average')).data,
        CurrencyFormatter.full(londonMid.average, 'GBP'),
      );

      Navigator.of(tester.element(find.byType(SalaryDistributionScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(TrendsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('TrendsScreen and BenchmarkScreen callback hooks are honored',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(900, 900));
      int trendsHooks = 0;
      int benchmarkHooks = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Column(
              children: <Widget>[
                Expanded(
                  child: TrendsScreen(
                    onOpenSalaryDistribution: () => trendsHooks++,
                  ),
                ),
                Expanded(
                  child: BenchmarkScreen(
                    onOpenSalaryDistribution: () => benchmarkHooks++,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('trends-salary-distribution-button')),
      );
      expect(trendsHooks, 1);
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-salary-distribution-button')),
      );
      expect(benchmarkHooks, 1);
      expect(find.byType(SalaryDistributionScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('BenchmarkScreen pushes SalaryDistributionScreen with segment',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(900, 900));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-salary-distribution-button')),
      );
      expect(find.byType(SalaryDistributionScreen), findsOneWidget);
      final SalaryDistributionScreen pushed =
          tester.widget<SalaryDistributionScreen>(
        find.byType(SalaryDistributionScreen),
      );
      expect(pushed.initialRole, sampleFlutterRole);
      expect(pushed.initialLocation, sampleBengaluru);
      expect(pushed.initialReferenceSalary, isNotNull);

      final SalaryRange defaultRange = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );
      expect(pushed.initialReferenceSalary, defaultRange.median);
      expect(tester.takeException(), isNull);
    });

    testWidgets('MainNavigationScreen keeps exactly five tabs and Trends works',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(1200, 900));
      expect(MainNavigationScreen.navItems.length, 5);
      expect(
        MainNavigationScreen.navItems
            .map((AppNavItem item) => item.label)
            .toList(),
        <String>['Home', 'Benchmark', 'Compare', 'Trends', 'Profile'],
      );

      await tester.pumpWidget(
        _wrap(const MainNavigationScreen(initialIndex: 3)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TrendsScreen), findsOneWidget);
      expect(
        find.byKey(const Key('trends-salary-distribution-card')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Overflow and theme sweeps', () {
    const List<Size> sizes = <Size>[
      Size(320, 568),
      Size(360, 640),
      Size(640, 360),
      Size(840, 500),
      Size(1280, 800),
    ];

    testWidgets('SalaryDistributionScreen has no overflow at any target size',
        (WidgetTester tester) async {
      for (final Size size in sizes) {
        _setViewSize(tester, size);
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark,
        ]) {
          await tester.pumpWidget(
            _wrap(
              SalaryDistributionScreen(
                key: ValueKey<String>('${size.width}-${theme.brightness}'),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Initial $size (${theme.brightness})',
          );

          // Scroll through the body so all lower cards and CTAs are laid out
          // and verified while visible in the viewport too.
          final Finder scrollFinder =
              find.byKey(const Key('salary-distribution-scroll'));
          final ScrollableState scrollable = tester.state<ScrollableState>(
            find
                .descendant(of: scrollFinder, matching: find.byType(Scrollable))
                .first,
          );
          for (final double offset in <double>[
            600,
            1400,
            2400,
            scrollable.position.maxScrollExtent,
          ]) {
            scrollable.position.jumpTo(
              offset.clamp(0.0, scrollable.position.maxScrollExtent).toDouble(),
            );
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: 'Scrolled $size (${theme.brightness})',
            );
          }

          // Also exercise cross-currency city grouping at this size.
          await _selectDropdown(
            tester,
            const Key('distribution-dimension-dropdown'),
            SalaryDistributionDimension.city.label,
          );
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets(
        'Both reusable charts handle long labels, 1 group and many groups',
        (WidgetTester tester) async {
      final List<List<SalaryDistributionPoint>> datasets =
          <List<SalaryDistributionPoint>>[
        <SalaryDistributionPoint>[
          SalaryDistributionPoint(
            id: 'only',
            label: 'Only one very long senior engineering management label',
            min: 95000,
            average: 120000,
            max: 145000,
            currency: 'USD',
          ),
        ],
        <SalaryDistributionPoint>[
          SalaryDistributionPoint(
            id: 'a',
            label: 'Zero spread',
            min: 50000,
            average: 50000,
            max: 50000,
            currency: 'USD',
          ),
          SalaryDistributionPoint(
            id: 'b',
            label: 'Asymmetric right-skewed distribution group',
            min: 20000,
            average: 48000,
            max: 250000,
            currency: 'USD',
          ),
        ],
        <SalaryDistributionPoint>[
          for (int i = 0; i < 7; i++)
            SalaryDistributionPoint(
              id: 'p$i',
              label: 'Custom bucket number $i with extended label text',
              min: 60000.0 + i * 12000,
              average: 82000.0 + i * 15000,
              max: 110000.0 + i * 19000,
              currency: 'USD',
            ),
        ],
      ];

      for (final Size size in <Size>[
        const Size(320, 568),
        const Size(640, 360),
      ]) {
        _setViewSize(tester, size);
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark,
        ]) {
          for (int d = 0; d < datasets.length; d++) {
            await tester.pumpWidget(
              _wrap(
                Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      children: <Widget>[
                        AppCard(
                          child: SalaryDistributionBarChart(
                            points: datasets[d],
                            currencyCode: 'USD',
                          ),
                        ),
                        AppSpacing.vGapMd,
                        AppCard.hero(
                          child: SalaryDistributionBarChart(
                            points: datasets[d],
                            currencyCode: 'USD',
                            onDark: true,
                          ),
                        ),
                        AppSpacing.vGapMd,
                        AppCard(
                          child: SalaryRangeDistributionChart(
                            points: datasets[d],
                            currencyCode: 'USD',
                            referenceSalary: 130000,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: 'dataset $d at $size (${theme.brightness})',
            );
          }
        }
      }
    });

    testWidgets('Embedded Trends and Benchmark screens stay overflow-free',
        (WidgetTester tester) async {
      for (final Size size in sizes) {
        _setViewSize(tester, size);
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark,
        ]) {
          await tester.pumpWidget(
            _wrap(
              MainNavigationScreen(
                key: ValueKey<String>('${size.width}-${theme.brightness}'),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();

          // Switch to Benchmark and Trends tabs directly (same pattern as
          // the M10 shell overflow test).
          await tester.tap(find.text('Benchmark').first);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Benchmark tab at $size (${theme.brightness})',
          );

          await tester.tap(find.text('Trends').first);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Trends tab at $size (${theme.brightness})',
          );

          // Scroll Trends down to the M13 distribution card and check again.
          final ScrollController trendsController = tester
              .widget<SingleChildScrollView>(
                find.byKey(const Key('trends-scroll')),
              )
              .controller!;
          trendsController
              .jumpTo(trendsController.position.maxScrollExtent * 0.45);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Trends M13 card visible at $size (${theme.brightness})',
          );
        }
      }
    });
  });
}

final List<SalaryDistributionPoint> _staticPoints = <SalaryDistributionPoint>[
  SalaryDistributionPoint(
    id: 'exp-0',
    label: '0–2 years',
    shortLabel: '0–2y',
    min: 864000,
    average: 1122000,
    max: 1380000,
  ),
  SalaryDistributionPoint(
    id: 'exp-3',
    label: '3–5 years',
    shortLabel: '3–5y',
    min: 1200000,
    average: 1700000,
    max: 2200000,
  ),
  SalaryDistributionPoint(
    id: 'exp-6',
    label: '6–10 years',
    shortLabel: '6–10y',
    min: 1620000,
    average: 2295000,
    max: 2970000,
  ),
  SalaryDistributionPoint(
    id: 'exp-11',
    label: '11+ years',
    shortLabel: '11+y',
    min: 2040000,
    average: 2890000,
    max: 3740000,
  ),
];
