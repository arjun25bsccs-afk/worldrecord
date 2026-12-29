import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/main_navigation_screen.dart';
import 'package:salary_scope/screens/salary_distribution_screen.dart';
import 'package:salary_scope/screens/trends_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/utils/market_benchmark.dart';
import 'package:salary_scope/utils/salary_trends.dart';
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

Future<void> _jumpTrendsScroll(
  WidgetTester tester,
  double fraction,
) async {
  final Finder scrollable = find
      .descendant(
        of: find.byKey(const Key('trends-scroll')),
        matching: find.byType(Scrollable),
      )
      .first;
  final ScrollableState state = tester.state<ScrollableState>(scrollable);
  final ScrollPosition position = state.position;
  position.jumpTo(position.maxScrollExtent * fraction);
  await tester.pumpAndSettle();
}

SalaryTrendSeries _series({
  String id = 'g1',
  String label = 'Group 1',
  String shortLabel = 'G1',
  List<double> values = const <double>[1000000, 1050000, 1100000],
  String currency = 'INR',
  String? nativeCurrency,
}) {
  return SalaryTrendSeries(
    id: id,
    label: label,
    shortLabel: shortLabel,
    currency: currency,
    nativeCurrency: nativeCurrency,
    points: <SalaryTrendPoint>[
      for (int i = 0; i < values.length; i++)
        SalaryTrendPoint(label: 'M${i + 1}', median: values[i]),
    ],
  );
}

void main() {
  group('Salary trends math, datasets and FX (pure)', () {
    test('dimension and format helpers match spec', () {
      expect(SalaryTrendDimension.values, hasLength(3));
      expect(
        SalaryTrendDimension.values
            .map((SalaryTrendDimension d) => d.label)
            .toList(),
        <String>['Experience levels', 'Job roles', 'Cities'],
      );

      expect(SalaryTrendFormat.percent(8.24), '+8.2%');
      expect(SalaryTrendFormat.percent(-2.04), '-2.0%');
      expect(SalaryTrendFormat.percent(0), '0.0%');
      expect(SalaryTrendFormat.percent(double.nan), '0.0%');
      expect(SalaryTrendFormat.percentAxisTick(0.1), '0%');
      expect(SalaryTrendFormat.percentAxisTick(12.6), '+13%');
      expect(SalaryTrendFormat.percentAxisTick(-3.4), '-3%');
      expect(
        SalaryTrendFormat.signedFullAmount(120000, 'INR'),
        '+₹1,20,000',
      );
      expect(
        SalaryTrendFormat.signedFullAmount(-25000, 'USD'),
        '-\$25,000',
      );
      expect(
          MarketBenchmark.annualGrowthFor(
            role: sampleFlutterRole,
            location: sampleBengaluru,
          ),
          closeTo(0.0803, 1e-9));
    });

    test('trendSeries defaults reproduce original mid/large series bit-for-bit',
        () {
      for (final JobRole role in sampleJobRoles) {
        for (final Location location in sampleLocations) {
          for (final int months in <int>[6, 12, 36]) {
            final List<SalaryTrendPoint> defaults = MarketBenchmark.trendSeries(
              role: role,
              location: location,
              months: months,
            );
            final List<SalaryTrendPoint> explicit = MarketBenchmark.trendSeries(
              role: role,
              location: location,
              months: months,
              experience: sampleMidExperience,
              companySize: sampleLarge,
              annualRateOverride: MarketBenchmark.annualGrowthFor(
                role: role,
                location: location,
              ),
              phaseKey: '${role.id}|${location.id}',
            );
            expect(defaults, hasLength(explicit.length));
            for (int i = 0; i < defaults.length; i++) {
              expect(defaults[i].label, explicit[i].label);
              expect(defaults[i].median, explicit[i].median);
            }
            expect(
              defaults.last.median,
              MarketBenchmark.rangeFor(role: role, location: location).median,
            );
          }
        }
      }
    });

    test('trendSeries optional segment parameters change pay and growth', () {
      final List<SalaryTrendPoint> entry = MarketBenchmark.trendSeries(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleEntryExperience,
      );
      final List<SalaryTrendPoint> lead = MarketBenchmark.trendSeries(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleLeadExperience,
      );
      expect(
        entry.last.median,
        MarketBenchmark.rangeFor(
          role: sampleFlutterRole,
          location: sampleBengaluru,
          experience: sampleEntryExperience,
        ).median,
      );
      expect(lead.last.median, greaterThan(entry.last.median));

      final List<SalaryTrendPoint> highGrowth = MarketBenchmark.trendSeries(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        annualRateOverride: 0.20,
      );
      expect(
        MarketBenchmark.changePercent(highGrowth),
        greaterThan(MarketBenchmark.changePercent(entry) + 5),
      );
    });

    test(
        'datasetFor produces experience, role and city groups with exact end medians',
        () {
      for (final SalaryTrendDimension dimension
          in SalaryTrendDimension.values) {
        for (final int months in <int>[6, 12, 36]) {
          final SalaryTrendComparisonDataset ds = SalaryTrendData.datasetFor(
            dimension: dimension,
            months: months,
          );
          expect(ds.dimension, dimension);
          expect(ds.months, months);
          expect(ds.currency, 'INR');
          expect(ds.isEmpty, isFalse);
          final int expectedPoints = months == 6 ? 6 : 12;
          expect(ds.pointCount, expectedPoints);
          expect(ds.labels, hasLength(expectedPoints));
          expect(
            ds.groups.every(
              (SalaryTrendSeries g) => g.pointCount == expectedPoints,
            ),
            isTrue,
          );
          if (months == 6) {
            expect(ds.labels.first, 'Jul');
            expect(ds.labels.last, 'Dec');
          }
        }
      }
    });

    test('experience dataset has four distinct bands anchored to ranges', () {
      final SalaryTrendComparisonDataset ds = SalaryTrendData.datasetFor(
        dimension: SalaryTrendDimension.experience,
        location: sampleLondon,
        currencyCode: 'USD',
        months: 12,
      );
      expect(ds.groups, hasLength(sampleExperienceRanges.length));
      expect(ds.currency, 'USD');
      for (int i = 0; i < sampleExperienceRanges.length; i++) {
        final ExperienceRange exp = sampleExperienceRanges[i];
        final SalaryTrendSeries g = ds.groups[i];
        final double expectedEnd = MarketBenchmark.convert(
          MarketBenchmark.rangeFor(
            role: sampleFlutterRole,
            location: sampleLondon,
            experience: exp,
          ).median,
          'GBP',
          'USD',
        );
        expect(g.label, exp.displayName);
        expect(g.nativeCurrency, 'GBP');
        expect(g.currency, 'USD');
        expect(g.wasConverted, isTrue);
        expect(g.endMedian, closeTo(expectedEnd, 0.01));
        expect(g.points, hasLength(12));
      }
      // Growth varies by experience band (not identical parallel lines).
      final Set<String> pcts = ds.groups
          .map((SalaryTrendSeries g) => g.changePercent.toStringAsFixed(3))
          .toSet();
      expect(pcts.length, greaterThan(1));
      final List<double> sorted = ds.groups
          .map((SalaryTrendSeries g) => g.changePercent)
          .toList()
        ..sort();
      expect(sorted.first, lessThan(sorted.last));
      // Entry band compounds faster in % than lead band by construction.
      expect(ds.groups.first.changePercent,
          greaterThan(ds.groups.last.changePercent));
    });

    test('role dataset holds experience/location constant and varies by role',
        () {
      final SalaryTrendComparisonDataset ds = SalaryTrendData.datasetFor(
        dimension: SalaryTrendDimension.role,
        location: sampleLondon,
        experience: sampleSeniorExperience,
        months: 12,
      );
      expect(ds.groups, hasLength(sampleJobRoles.length));
      expect(ds.currency, 'GBP');
      expect(ds.hasMixedCurrencies, isFalse);
      for (int i = 0; i < sampleJobRoles.length; i++) {
        final JobRole role = sampleJobRoles[i];
        expect(ds.groups[i].id, role.id);
        expect(ds.groups[i].label, role.title);
        expect(
          ds.groups[i].endMedian,
          closeTo(
            MarketBenchmark.rangeFor(
              role: role,
              location: sampleLondon,
              experience: sampleSeniorExperience,
            ).median,
            0.01,
          ),
        );
      }
      final double flutterPct = ds.groups
          .firstWhere((SalaryTrendSeries g) => g.id == sampleFlutterRole.id)
          .changePercent;
      final double designerPct = ds.groups
          .firstWhere((SalaryTrendSeries g) => g.id == sampleDesignerRole.id)
          .changePercent;
      expect(flutterPct, greaterThan(designerPct));
    });

    test('city dataset converts all cities to one shared currency offline', () {
      for (final String code in MarketBenchmark.supportedCurrencies) {
        final SalaryTrendComparisonDataset ds = SalaryTrendData.datasetFor(
          dimension: SalaryTrendDimension.city,
          location: sampleLondon,
          currencyCode: code,
          months: 12,
        );
        expect(ds.currency, code);
        expect(ds.groups, hasLength(sampleLocations.length));
        for (int i = 0; i < sampleLocations.length; i++) {
          final Location loc = sampleLocations[i];
          final String native = MarketBenchmark.currencyForLocation(loc);
          final SalaryTrendSeries g = ds.groups[i];
          expect(g.nativeCurrency, native);
          expect(g.currency, code);
          expect(g.wasConverted, native != code);
          expect(g.label, loc.city);
          expect(
            g.endMedian,
            closeTo(
              MarketBenchmark.convert(
                MarketBenchmark.rangeFor(
                  role: sampleFlutterRole,
                  location: loc,
                  experience: sampleMidExperience,
                ).median,
                native,
                code,
              ),
              0.01,
            ),
          );
        }
        expect(ds.hasMixedCurrencies, isTrue);
      }

      // Native-currency dataset does not convert the selected city.
      final SalaryTrendComparisonDataset nativeDs = SalaryTrendData.datasetFor(
        dimension: SalaryTrendDimension.city,
        location: sampleLondon,
      );
      expect(nativeDs.currency, 'GBP');
      final SalaryTrendSeries london = nativeDs.groups
          .firstWhere((SalaryTrendSeries g) => g.label == 'London');
      expect(london.wasConverted, isFalse);
      final SalaryTrendSeries bengaluru = nativeDs.groups
          .firstWhere((SalaryTrendSeries g) => g.label == 'Bengaluru');
      expect(bengaluru.wasConverted, isTrue);
    });

    test('convertSeries preserves labels and percentage changes', () {
      final List<SalaryTrendPoint> base = MarketBenchmark.trendSeries(
        role: sampleBackendRole,
        location: sampleLondon,
        months: 36,
      );
      final List<SalaryTrendPoint> converted =
          SalaryTrendData.convertSeries(base, 'GBP', 'INR');
      expect(converted, hasLength(base.length));
      for (int i = 0; i < base.length; i++) {
        expect(converted[i].label, base[i].label);
        expect(
          converted[i].median,
          closeTo(MarketBenchmark.convert(base[i].median, 'GBP', 'INR'), 0.01),
        );
      }
      expect(
        MarketBenchmark.changePercent(converted),
        closeTo(MarketBenchmark.changePercent(base), 1e-9),
      );
      expect(
        identical(SalaryTrendData.convertSeries(base, 'GBP', 'GBP'), base),
        isFalse,
      );
    });

    test('horizon buckets normalize months and labels correctly', () {
      expect(SalaryTrendData.normalizeMonths(1), 6);
      expect(SalaryTrendData.normalizeMonths(6), 6);
      expect(SalaryTrendData.normalizeMonths(9), 12);
      expect(SalaryTrendData.normalizeMonths(12), 12);
      expect(SalaryTrendData.normalizeMonths(18), 36);

      final SalaryTrendComparisonDataset m6 = SalaryTrendData.datasetFor(
        dimension: SalaryTrendDimension.experience,
        months: 6,
      );
      expect(m6.labels, <String>['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']);
      expect(m6.periodLabel, '6 months');
      expect(
          m6.groups.every((SalaryTrendSeries g) => g.pointCount == 6), isTrue);

      final SalaryTrendComparisonDataset m36 = SalaryTrendData.datasetFor(
        dimension: SalaryTrendDimension.experience,
        months: 36,
      );
      expect(m36.pointCount, 12);
      expect(m36.labels.first, 'Q1 24');
      expect(m36.labels.last, 'Q4 26');
      expect(m36.periodLabel, '3 years');

      final SalaryTrendComparisonDataset defaults =
          SalaryTrendData.defaultDataset();
      expect(defaults.groups, hasLength(4));
      expect(defaults.currency, 'INR');
      expect(defaults.dimension, SalaryTrendDimension.experience);
    });

    test('SalaryTrendSeries metrics, clamping and guards behave correctly', () {
      final SalaryTrendSeries s = _series(
        values: <double>[1000000, 1200000, 1250000],
        nativeCurrency: 'USD',
        currency: 'INR',
      );
      expect(s.startMedian, 1000000);
      expect(s.endMedian, 1250000);
      expect(s.changeAmount, 250000);
      expect(s.changePercent, closeTo(25, 1e-9));
      expect(s.minMedian, 1000000);
      expect(s.maxMedian, 1250000);
      expect(s.wasConverted, isTrue);
      expect(s.percentChangeAt(0), 0);
      expect(s.percentChangeAt(1), closeTo(20, 1e-9));
      expect(s.percentChangeAt(99), closeTo(25, 1e-9));
      expect(s.valueAt(-3), 1000000);
      expect(s.changeAmountAt(1), 200000);
      expect(s.valueFor(2, TrendLineValueMode.level), 1250000);
      expect(
          s.valueFor(2, TrendLineValueMode.percentChange), closeTo(25, 1e-9));
      expect(s.summaryAt(2, percentMode: true), '+25.0%');
      expect(
        s.summaryAt(0, percentMode: false),
        CurrencyFormatter.compact(1000000, 'INR'),
      );
      expect(s.semanticSummary, contains('Group 1'));
      expect(s.axisLabel, 'G1');

      final SalaryTrendSeries negativeInput = _series(
        values: <double>[-500, double.nan, 100],
      );
      expect(negativeInput.points.first.median, 0);
      expect(negativeInput.points[1].median, 0);
      expect(negativeInput.changePercent, 0); // start == 0 guard

      final SalaryTrendSeries empty = SalaryTrendSeries(
        id: 'empty',
        label: 'Empty',
        points: const <SalaryTrendPoint>[],
      );
      expect(empty.isEmpty, isTrue);
      expect(empty.valueAt(0), 0);
      expect(empty.percentChangeAt(0), 0);
      expect(empty.changePercent, 0);
    });

    test('TrendAxisRange maps, ticks and handles degenerate ranges', () {
      final TrendAxisRange empty = TrendAxisRange.fromValues(const <double>[]);
      expect(empty.min, 0);
      expect(empty.max, greaterThan(empty.min));
      expect(empty.ticks(5), hasLength(5));

      final TrendAxisRange flat = TrendAxisRange.fromValues(<double>[10, 10]);
      expect(flat.span, greaterThan(0));
      expect(flat.fraction(10), inInclusiveRange(0, 1));

      final TrendAxisRange pct = TrendAxisRange.fromValues(
        <double>[-4, 12],
        includeZero: true,
        paddingRatio: 0.1,
      );
      expect(pct.min, lessThan(0));
      expect(pct.max, greaterThan(12));
      expect(pct.fraction(0), greaterThan(0));
      expect(pct.fraction(0), lessThan(1));
      final List<double> ticks = pct.ticks(5);
      expect(ticks.first, closeTo(pct.max, 1e-9));
      expect(ticks.last, closeTo(pct.min, 1e-9));
      expect(ticks[0] - ticks[1], closeTo(ticks[1] - ticks[2], 1e-9));
      expect(pct.fraction(-999), 0);
      expect(pct.fraction(999), 1);
      expect(pct.fraction(double.nan), 0);
      expect(pct.valueAtFraction(0), closeTo(pct.min, 1e-9));
      expect(pct.valueAtFraction(1), closeTo(pct.max, 1e-9));

      final TrendAxisRange salaryAxis = TrendAxisRange.fromValues(
        <double>[100, 120],
        floorAtZero: true,
      );
      expect(salaryAxis.min, greaterThanOrEqualTo(0));
    });

    test('dataset aggregate metrics and axis ranges match groups', () {
      final List<SalaryTrendSeries> groups = <SalaryTrendSeries>[
        _series(id: 'a', values: <double>[100, 110]), // +10%
        _series(id: 'b', values: <double>[100, 125]), // +25%
        _series(id: 'c', values: <double>[100, 105]), // +5%
      ];
      final SalaryTrendComparisonDataset ds = SalaryTrendComparisonDataset(
        dimension: SalaryTrendDimension.role,
        currency: 'inr',
        months: 12,
        groups: groups,
      );
      expect(ds.currency, 'INR');
      expect(ds.averageChangePercent, closeTo((10 + 25 + 5) / 3, 1e-9));
      expect(ds.fastestGrowing?.id, 'b');
      expect(ds.slowestGrowing?.id, 'c');
      expect(ds.labels, <String>['M1', 'M2']);

      final TrendAxisRange levelAxis = ds.axisRangeFor(
        groups,
        TrendLineValueMode.level,
      );
      expect(levelAxis.min, lessThanOrEqualTo(100));
      expect(levelAxis.max, greaterThanOrEqualTo(125));

      final TrendAxisRange pctAxis = ds.axisRangeFor(
        groups,
        TrendLineValueMode.percentChange,
      );
      expect(pctAxis.min, lessThanOrEqualTo(0));
      expect(pctAxis.max, greaterThanOrEqualTo(25));

      final SalaryTrendComparisonDataset empty = SalaryTrendComparisonDataset(
        dimension: SalaryTrendDimension.role,
        currency: 'INR',
        months: 12,
        groups: const <SalaryTrendSeries>[],
      );
      expect(empty.isEmpty, isTrue);
      expect(empty.labels, isEmpty);
      expect(empty.fastestGrowing, isNull);
      expect(empty.slowestGrowing, isNull);
      expect(empty.averageChangePercent, 0);

      // Determinism across repeated builds (pure offline sample data).
      final SalaryTrendComparisonDataset first =
          SalaryTrendData.defaultDataset();
      final SalaryTrendComparisonDataset second =
          SalaryTrendData.defaultDataset();
      for (int g = 0; g < first.groups.length; g++) {
        for (int i = 0; i < first.groups[g].pointCount; i++) {
          expect(
            first.groups[g].points[i].median,
            second.groups[g].points[i].median,
          );
        }
      }
    });
  });

  group('SalaryTrendLineChart widget', () {
    final List<SalaryTrendSeries> sampleSeries = <SalaryTrendSeries>[
      _series(id: 'g1', label: 'Group one', shortLabel: 'One'),
      _series(
          id: 'g2',
          label: 'Group two',
          shortLabel: 'Two',
          values: <double>[800000, 860000, 940000]),
      _series(
          id: 'g3',
          label: 'Group three',
          shortLabel: 'Three',
          values: <double>[1200000, 1210000, 1260000]),
      _series(
          id: 'g4',
          label: 'Group four',
          shortLabel: 'Four',
          values: <double>[900000, 990000, 1080000]),
    ];

    testWidgets('renders legend, detail strip and last period by default',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      final List<int> periods = <int>[];
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: SalaryTrendLineChart(
                series: sampleSeries,
                onPeriodSelected: periods.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final SalaryTrendSeries s in sampleSeries) {
        expect(find.byKey(Key('trend-line-legend-${s.id}')), findsOneWidget);
        expect(
            find.byKey(Key('trend-line-detail-item-${s.id}')), findsOneWidget);
      }
      expect(find.byKey(const Key('trend-line-empty')), findsNothing);
      expect(
        _textData(tester, const Key('trend-line-detail-period')),
        'M3',
      );
      for (final SalaryTrendSeries s in sampleSeries) {
        expect(
          _textData(tester, Key('trend-line-detail-value-${s.id}')),
          CurrencyFormatter.compact(s.endMedian, s.currency),
        );
      }
      expect(
        find.byWidgetPredicate(
          (Widget w) =>
              w is CustomPaint && w.painter is SalaryTrendLinesPainter,
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'legend toggles series, protects last one and Show all restores',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: SalaryTrendLineChart(series: sampleSeries),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.byKey(const Key('trend-line-legend-g1')));
      expect(find.byKey(const Key('trend-line-detail-item-g1')), findsNothing);
      expect(find.byKey(const Key('trend-line-show-all')), findsOneWidget);

      // Hide g2, g3 leaving only g4 visible; g4 must stay protected.
      await _tapVisible(tester, find.byKey(const Key('trend-line-legend-g2')));
      await _tapVisible(tester, find.byKey(const Key('trend-line-legend-g3')));
      expect(
          find.byKey(const Key('trend-line-detail-item-g4')), findsOneWidget);
      await _tapVisible(tester, find.byKey(const Key('trend-line-legend-g4')));
      expect(
          find.byKey(const Key('trend-line-detail-item-g4')), findsOneWidget);

      await _tapVisible(tester, find.byKey(const Key('trend-line-show-all')));
      expect(find.byKey(const Key('trend-line-show-all')), findsNothing);
      for (final SalaryTrendSeries s in sampleSeries) {
        expect(
            find.byKey(Key('trend-line-detail-item-${s.id}')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('period column/label taps update detail and callback',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      final List<int> periods = <int>[];
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: SalaryTrendLineChart(
                series: sampleSeries,
                onPeriodSelected: periods.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.byKey(const Key('trend-line-column-1')));
      expect(periods, <int>[1]);
      expect(_textData(tester, const Key('trend-line-detail-period')), 'M2');
      expect(
        _textData(tester, const Key('trend-line-detail-value-g2')),
        CurrencyFormatter.compact(860000, 'INR'),
      );

      await _tapVisible(tester, find.byKey(const Key('trend-line-label-0')));
      expect(periods, <int>[1, 0]);
      expect(_textData(tester, const Key('trend-line-detail-period')), 'M1');
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'controlled selectedIndex is respected and percent mode normalizes',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      final List<int> periods = <int>[];
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: SalaryTrendLineChart(
                series: sampleSeries,
                mode: TrendLineValueMode.percentChange,
                selectedIndex: 0,
                onPeriodSelected: periods.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final SalaryTrendSeries s in sampleSeries) {
        expect(
          _textData(tester, Key('trend-line-detail-value-${s.id}')),
          '0.0%',
        );
      }
      await _tapVisible(tester, find.byKey(const Key('trend-line-column-2')));
      expect(periods, <int>[2]);
      // Controlled index still 0 until parent updates.
      expect(_textData(tester, const Key('trend-line-detail-period')), 'M1');

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: SalaryTrendLineChart(
                series: sampleSeries,
                mode: TrendLineValueMode.percentChange,
                selectedIndex: 2,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_textData(tester, const Key('trend-line-detail-period')), 'M3');
      expect(
        _textData(tester, const Key('trend-line-detail-value-g2')),
        SalaryTrendFormat.percent(sampleSeries[1].changePercent),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty states and onDark surfaces render cleanly',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  const SalaryTrendLineChart(series: <SalaryTrendSeries>[]),
                  SalaryTrendLineChart(
                    series: <SalaryTrendSeries>[
                      _series(values: const <double>[])
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trend-line-empty')), findsNWidgets(2));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: AppCard.hero(
              child: SalaryTrendLineChart(
                series: sampleSeries,
                onDark: true,
                highlightedSeriesId: 'g2',
              ),
            ),
          ),
          theme: AppTheme.light,
        ),
      );
      await tester.pumpAndSettle();
      final Text periodText = tester
          .widget<Text>(find.byKey(const Key('trend-line-detail-period')));
      expect(periodText.style?.color, AppColors.white);
      expect(tester.takeException(), isNull);
    });
  });

  group('SalaryChangeBarChart widget', () {
    final List<SalaryTrendSeries> groups = <SalaryTrendSeries>[
      _series(
          id: 'c1',
          label: 'Bengaluru',
          values: <double>[1000000, 1120000],
          currency: 'INR'),
      _series(
          id: 'c2',
          label: 'London',
          values: <double>[8400000, 9000000],
          currency: 'INR',
          nativeCurrency: 'GBP'),
      _series(
          id: 'c3',
          label: 'Remote',
          values: <double>[11000000, 12600000],
          currency: 'INR',
          nativeCurrency: 'USD'),
    ];

    testWidgets('renders rows, bars, pct/amount labels and FX badges',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: SalaryChangeBarChart(groups: groups),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final SalaryTrendSeries g in groups) {
        expect(find.byKey(Key('trend-change-row-${g.id}')), findsOneWidget);
        expect(
          _textData(tester, Key('trend-change-pct-${g.id}')),
          SalaryTrendFormat.percent(g.changePercent),
        );
        expect(
          _textData(tester, Key('trend-change-amount-${g.id}')),
          SalaryTrendFormat.signedFullAmount(g.changeAmount, 'INR'),
        );
      }
      expect(find.byKey(const Key('trend-change-fx-c1')), findsNothing);
      expect(find.byKey(const Key('trend-change-fx-c2')), findsOneWidget);
      expect(_textDataInRow(tester, 'c2', 'GBP → INR'), 'GBP → INR');
      expect(find.text('USD → INR'), findsOneWidget);

      double widthOf(String id) =>
          tester.getSize(find.byKey(Key('trend-change-bar-fill-$id'))).width;
      expect(widthOf('c3'), greaterThan(widthOf('c2')));
      expect(widthOf('c2'), greaterThan(widthOf('c1')));
      expect(tester.takeException(), isNull);
    });

    testWidgets('selection updates detail strip and invokes callback',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      final List<String> selectedIds = <String>[];
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: SalaryChangeBarChart(
                groups: groups,
                onGroupSelected: (SalaryTrendSeries g) => selectedIds.add(g.id),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        _textData(tester, const Key('trend-change-detail-title')),
        'Bengaluru',
      );
      await _tapVisible(tester, find.byKey(const Key('trend-change-row-c3')));
      expect(selectedIds, <String>['c3']);
      expect(
        _textData(tester, const Key('trend-change-detail-title')),
        'Remote',
      );
      expect(
        _textData(tester, const Key('trend-change-detail-start')),
        CurrencyFormatter.full(groups[2].startMedian, 'INR'),
      );
      expect(
        _textData(tester, const Key('trend-change-detail-end')),
        CurrencyFormatter.full(groups[2].endMedian, 'INR'),
      );
      expect(find.textContaining('USD'), findsWidgets);

      // Controlled selection stays on c1 until parent updates.
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: SalaryChangeBarChart(
                groups: groups,
                selectedGroupId: 'c1',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.byKey(const Key('trend-change-row-c2')));
      expect(
        _textData(tester, const Key('trend-change-detail-title')),
        'Bengaluru',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty state and onDark theme render without overflow',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(320, 568));
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: SingleChildScrollView(
              child: SalaryChangeBarChart(groups: <SalaryTrendSeries>[]),
            ),
          ),
          theme: AppTheme.dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trend-change-empty')), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            backgroundColor: AppColors.navy,
            body: SingleChildScrollView(
              child: SalaryChangeBarChart(groups: groups, onDark: true),
            ),
          ),
          theme: AppTheme.light,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('TrendsScreen M14 integration', () {
    testWidgets(
        'default experience breakdown renders alongside M10/M13 widgets',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const Scaffold(body: TrendsScreen())));
      await tester.pumpAndSettle();

      expect(find.byType(TrendBarChart), findsOneWidget);
      expect(find.byType(SalaryDistributionBarChart), findsOneWidget);
      expect(find.byType(SalaryTrendLineChart), findsOneWidget);
      expect(find.byType(SalaryChangeBarChart), findsOneWidget);

      expect(find.text('Experience levels'), findsOneWidget);
      expect(find.text('Job roles'), findsOneWidget);
      expect(find.text('Cities'), findsOneWidget);
      expect(find.text('6M'), findsOneWidget);
      expect(find.text('3Y'), findsOneWidget);
      expect(find.text('1Y'), findsOneWidget);

      final SalaryTrendLineChart line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.series, hasLength(sampleExperienceRanges.length));
      expect(line.mode, TrendLineValueMode.level);
      expect(find.byKey(const Key('trends-fx-note')), findsNothing);
      expect(find.textContaining('Annual GBP'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'switches across job roles, cities, currency, horizon and modes',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const Scaffold(body: TrendsScreen())));
      await tester.pumpAndSettle();

      // Switch to Job roles.
      await _tapVisible(tester, find.text('Job roles'));
      SalaryTrendLineChart line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.series, hasLength(sampleJobRoles.length));
      expect(
        line.series.map((SalaryTrendSeries s) => s.label).toList(),
        sampleJobRoles.map((JobRole r) => r.title).toList(),
      );

      // Filter role comparison by 6–10 years experience level.
      await _selectDropdown(
        tester,
        const Key('trends-m14-experience-dropdown'),
        sampleSeniorExperience.displayName,
      );
      line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      for (int i = 0; i < sampleJobRoles.length; i++) {
        final double expectedEnd = MarketBenchmark.rangeFor(
          role: sampleJobRoles[i],
          location: sampleBengaluru,
          experience: sampleSeniorExperience,
        ).median;
        expect(line.series[i].endMedian, closeTo(expectedEnd, 0.01));
      }

      // Switch to percent change mode.
      await _tapVisible(
        tester,
        find.byKey(const Key('trends-line-mode-percentChange')),
      );
      line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.mode, TrendLineValueMode.percentChange);
      expect(
        _textData(
            tester, Key('trend-line-detail-value-${line.series.first.id}')),
        SalaryTrendFormat.percent(line.series.first.changePercent),
      );

      // Switch to Cities: native INR -> mixed currencies + FX badges.
      await _tapVisible(tester, find.text('Cities'));
      line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.series, hasLength(sampleLocations.length));
      expect(line.currencyCode, 'INR');
      expect(find.byKey(const Key('trends-fx-note')), findsOneWidget);
      expect(find.text('USD → INR'), findsOneWidget);
      expect(find.text('GBP → INR'), findsOneWidget);

      // Convert cities to GBP via display currency selector.
      await _selectDropdown(
        tester,
        const Key('trends-currency-dropdown'),
        'GBP',
      );
      line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.currencyCode, 'GBP');
      final SalaryTrendSeries londonGroup = line.series.firstWhere(
        (SalaryTrendSeries s) => s.label == 'London',
      );
      expect(londonGroup.wasConverted, isFalse);
      expect(find.text('GBP → INR'), findsNothing);

      // Selecting a row in change chart highlights matching line series.
      await _tapVisible(
        tester,
        find.byKey(Key('trend-change-row-${sampleRemoteGlobal.id}')),
      );
      line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.highlightedSeriesId, sampleRemoteGlobal.id);

      // Changing top location keeps manual currency (GBP).
      await _selectDropdown(
          tester, const Key('trends-location-dropdown'), 'Bengaluru');
      line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.currencyCode, 'GBP');

      // Time horizon 6M updates M14 series to 6 points without 6M text duplicates.
      await _tapVisible(tester, find.text('6M'));
      line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.series.every((SalaryTrendSeries s) => s.pointCount == 6),
          isTrue);
      expect(find.byKey(const Key('trend-bar-5')), findsOneWidget);
      expect(find.byKey(const Key('trend-bar-6')), findsNothing);

      await _tapVisible(tester, find.text('3Y'));
      line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.series.first.points.first.label, 'Q1 24');
      expect(line.series.every((SalaryTrendSeries s) => s.pointCount == 12),
          isTrue);
      expect(find.byKey(const Key('trend-bar-11')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('auto currency follows location until manually overridden',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const Scaffold(body: TrendsScreen())));
      await tester.pumpAndSettle();

      await _selectDropdown(
        tester,
        const Key('trends-location-dropdown'),
        'London',
      );
      SalaryTrendLineChart line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.currencyCode, 'GBP');
      expect(find.textContaining('Annual GBP'), findsOneWidget);

      await _selectDropdown(
        tester,
        const Key('trends-currency-dropdown'),
        'USD',
      );
      await _selectDropdown(
        tester,
        const Key('trends-location-dropdown'),
        'Remote',
      );
      line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.currencyCode, 'USD');
    });

    testWidgets('preserves M10/M13 median updates, distribution CTA and hook',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const Scaffold(body: TrendsScreen())));
      await tester.pumpAndSettle();

      final String before =
          _textData(tester, const Key('trends-current-median'));
      await _selectDropdown(
        tester,
        const Key('trends-role-dropdown'),
        sampleBackendRole.title,
      );
      final String after =
          _textData(tester, const Key('trends-current-median'));
      expect(after, isNot(before));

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
      expect(pushed.initialLocation, sampleLondon);
      expect(pushed.initialRole, sampleBackendRole);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TrendsScreen), findsOneWidget);

      int hookCalls = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: TrendsScreen(
              onOpenSalaryDistribution: () => hookCalls++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const Key('trends-salary-distribution-button')),
      );
      expect(hookCalls, 1);
      expect(find.byType(SalaryDistributionScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('works inside MainNavigationScreen five-tab shell',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const MainNavigationScreen()));
      await tester.pumpAndSettle();

      expect(MainNavigationScreen.navItems, hasLength(5));
      expect(
        MainNavigationScreen.navItems.map((AppNavItem e) => e.label).toList(),
        <String>['Home', 'Benchmark', 'Compare', 'Trends', 'Profile'],
      );

      await tester.tap(find.text('Trends').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trends-bar-chart')), findsOneWidget);
      expect(find.byType(SalaryTrendLineChart), findsOneWidget);
      expect(find.byType(SalaryChangeBarChart), findsOneWidget);

      await _tapVisible(tester, find.text('Job roles'));
      final SalaryTrendLineChart line = tester
          .widget<SalaryTrendLineChart>(find.byType(SalaryTrendLineChart));
      expect(line.series, hasLength(3));
      expect(tester.takeException(), isNull);
    });
  });

  group('M14 responsiveness and theming sweeps', () {
    const List<Size> sizes = <Size>[
      Size(320, 568),
      Size(360, 640),
      Size(640, 360),
      Size(840, 500),
      Size(1280, 800),
    ];

    testWidgets('TrendsScreen has zero overflow across sizes and themes',
        (WidgetTester tester) async {
      for (final Size size in sizes) {
        _setViewSize(tester, size);
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark
        ]) {
          await tester.pumpWidget(
            _wrap(
              const Scaffold(body: TrendsScreen()),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Initial TrendsScreen at $size (${theme.brightness})',
          );

          for (final double fraction in <double>[0.2, 0.4, 0.6, 0.8, 1.0]) {
            await _jumpTrendsScroll(tester, fraction);
            expect(
              tester.takeException(),
              isNull,
              reason: 'Scroll $fraction at $size (${theme.brightness})',
            );
          }

          if (size.width == 320) {
            await _tapVisible(tester, find.text('Job roles'));
            await _tapVisible(
              tester,
              find.byKey(const Key('trends-line-mode-percentChange')),
            );
            expect(
              tester.takeException(),
              isNull,
              reason: 'Role + % mode at $size (${theme.brightness})',
            );

            await _tapVisible(tester, find.text('Cities'));
            await _selectDropdown(
              tester,
              const Key('trends-currency-dropdown'),
              'USD',
            );
            expect(
              tester.takeException(),
              isNull,
              reason: 'City USD at $size (${theme.brightness})',
            );
          }
        }
      }
    });

    testWidgets(
        'both new charts tolerate narrow widths, long labels and dark mode',
        (WidgetTester tester) async {
      final List<SalaryTrendSeries> longLabelSeries = <SalaryTrendSeries>[
        _series(
          id: 'long1',
          label: 'Senior Product Design Lead (Global Remote)',
          shortLabel: 'Sr Product Design Lead',
          values: <double>[123456789, 125000000],
          currency: 'INR',
          nativeCurrency: 'USD',
        ),
        _series(
          id: 'long2',
          label: 'Principal Backend Architect (Enterprise)',
          shortLabel: 'Principal Backend Architect',
          values: <double>[98000000, 101000000],
          currency: 'INR',
        ),
      ];
      for (final Size size in <Size>[
        const Size(320, 568),
        const Size(360, 640)
      ]) {
        _setViewSize(tester, size);
        for (final bool dark in <bool>[false, true]) {
          await tester.pumpWidget(
            _wrap(
              Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: <Widget>[
                        AppCard(
                          padding: AppSpacing.cardPaddingCompact,
                          child: SalaryTrendLineChart(
                            series: longLabelSeries,
                            onDark: dark,
                          ),
                        ),
                        AppCard(
                          padding: AppSpacing.cardPaddingCompact,
                          child: SalaryChangeBarChart(
                            groups: longLabelSeries,
                            onDark: dark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              theme: dark ? AppTheme.dark : AppTheme.light,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Long labels at $size dark=$dark',
          );
        }
      }
    });

    testWidgets('MainNavigationScreen Trends tab overflow sweep',
        (WidgetTester tester) async {
      for (final Size size in sizes) {
        _setViewSize(tester, size);
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark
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
          await tester.tap(find.text('Trends').first);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Shell Trends tab at $size (${theme.brightness})',
          );
          await _jumpTrendsScroll(tester, 0.35);
          expect(tester.takeException(), isNull);
          await _jumpTrendsScroll(tester, 0.65);
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}

String _textData(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data ?? '';

String _textDataInRow(WidgetTester tester, String groupId, String expected) {
  final Finder inRow = find.descendant(
    of: find.byKey(Key('trend-change-row-$groupId')),
    matching: find.text(expected),
  );
  expect(inRow, findsOneWidget);
  return tester.widget<Text>(inRow).data ?? '';
}
