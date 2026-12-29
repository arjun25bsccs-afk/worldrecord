import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/benchmark_screen.dart';
import 'package:salary_scope/screens/dashboard_screen.dart';
import 'package:salary_scope/screens/main_navigation_screen.dart';
import 'package:salary_scope/screens/negotiation_tips_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/utils/market_benchmark.dart';
import 'package:salary_scope/utils/negotiation_playbook.dart';
import 'package:salary_scope/utils/salary_comparison.dart';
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

Future<void> _tapKey(WidgetTester tester, Key key) async {
  await _tapVisible(tester, find.byKey(key));
}

void main() {
  // ---------------------------------------------------------------------
  // Pure-Dart playbook logic
  // ---------------------------------------------------------------------
  group('NegotiationPlaybook pure', () {
    test('categories exposes all, derived sample categories and saved', () {
      expect(NegotiationPlaybook.categories,
          <String>['all', 'research', 'compensation', 'timing']);
    });

    test('categoryLabel maps filter values to friendly labels', () {
      expect(NegotiationPlaybook.categoryLabel('all'), 'All tips');
      expect(NegotiationPlaybook.categoryLabel('research'), 'Research');
      expect(
        NegotiationPlaybook.categoryLabel('compensation'),
        'Compensation',
      );
      expect(NegotiationPlaybook.categoryLabel('timing'), 'Timing');
      expect(NegotiationPlaybook.categoryLabel('saved'), 'Saved');
      expect(NegotiationPlaybook.categoryLabel('custom'), 'Custom');
    });

    test('filterTips returns all sample tips ordered by priority', () {
      final List<NegotiationTip> tips = NegotiationPlaybook.filterTips();
      expect(tips.map((NegotiationTip t) => t.id),
          <String>['tip-market-data', 'tip-total-comp', 'tip-timing']);
    });

    test('filterTips by category returns the matching tip only', () {
      expect(
        NegotiationPlaybook.filterTips(category: 'research').map((t) => t.id),
        <String>['tip-market-data'],
      );
      expect(
        NegotiationPlaybook.filterTips(
          category: 'compensation',
        ).map((t) => t.id),
        <String>['tip-total-comp'],
      );
      expect(
        NegotiationPlaybook.filterTips(category: 'timing').map((t) => t.id),
        <String>['tip-timing'],
      );
    });

    test('filterTips saved only matches saved ids', () {
      expect(
        NegotiationPlaybook.filterTips(
          category: 'saved',
          savedIds: <String>{'tip-total-comp', 'tip-timing'},
        ).map((t) => t.id),
        <String>['tip-total-comp', 'tip-timing'],
      );
    });

    test('filterTips relevantOnly filters by role applicability', () {
      expect(
        NegotiationPlaybook.filterTips(
          relevantOnly: true,
          roleTitle: sampleFlutterRole.title,
        ).map((t) => t.id),
        <String>['tip-market-data', 'tip-total-comp', 'tip-timing'],
      );
      final List<NegotiationTip> source = <NegotiationTip>[
        const NegotiationTip(
          id: 'tip-custom',
          title: 'Backend only tip',
          description: 'Only for backend roles.',
          category: 'research',
          priority: 9,
          suggestedScript: 'For backend work, see the market band.',
          applicableRoles: <String>['Backend'],
        ),
      ];
      expect(
        NegotiationPlaybook.filterTips(
          source: source,
          relevantOnly: true,
          roleTitle: sampleFlutterRole.title,
        ),
        isEmpty,
      );
      expect(
        NegotiationPlaybook.filterTips(
          source: source,
          relevantOnly: false,
          roleTitle: sampleFlutterRole.title,
        ).length,
        1,
      );
    });

    test('filterTips does not mutate source', () {
      final List<NegotiationTip> source = <NegotiationTip>[
        sampleTotalCompTip.copyWith(priority: 1),
      ];
      final List<NegotiationTip> copy = source.toList();
      NegotiationPlaybook.filterTips(source: source);
      expect(source, copy);
    });

    test('salary validation and parsing helpers', () {
      expect(NegotiationPlaybook.validateSalary('1800000'), isNull);
      expect(NegotiationPlaybook.parseValidSalary('1800000'), 1800000.0);
      expect(NegotiationPlaybook.validateSalary('abc'),
          'Enter a valid numeric salary');
      expect(NegotiationPlaybook.parseValidSalary('abc'), isNull);
      expect(
          NegotiationPlaybook.validateSalary(''), 'Enter your current salary');
      expect(
        NegotiationPlaybook.validateSalary('0'),
        'Salary must be greater than 0',
      );
      expect(
        NegotiationPlaybook.validateSalary('1000000000'),
        'Salary must be below 1,000,000,000',
      );
      expect(NegotiationPlaybook.parseValidSalary('-5'), isNull);
    });

    test('convertRange converts values, keeps ordering and metadata', () {
      final SalaryRange inr = sampleInrRange;
      final SalaryRange usd = NegotiationPlaybook.convertRange(inr, 'USD');
      expect(usd.currency, 'USD');
      expect(usd.min, 14286);
      expect(usd.median, 19643);
      expect(usd.max, 26190);
      expect(usd.min <= usd.median && usd.median <= usd.max, isTrue);
      expect(usd.sampleSize, inr.sampleSize);
      final SalaryRange back = NegotiationPlaybook.convertRange(usd, 'INR');
      expect(back.currency, 'INR');
      expect(back.min, closeTo(inr.min, 1000));
      expect(back.median, closeTo(inr.median, 1000));
      expect(back.max, closeTo(inr.max, 1000));
      final SalaryRange same = NegotiationPlaybook.convertRange(inr, 'INR');
      expect(same, inr);
    });

    test('indicatorFor, vsMedianLabel and ordinal', () {
      final SalaryRange range = sampleInrRange;
      expect(NegotiationPlaybook.indicatorFor(1000000, range),
          MarketSalaryIndicator.belowMarket);
      expect(NegotiationPlaybook.indicatorFor(1650000, range),
          MarketSalaryIndicator.marketRange);
      expect(NegotiationPlaybook.indicatorFor(2300000, range),
          MarketSalaryIndicator.aboveMarket);
      expect(
        NegotiationPlaybook.vsMedianLabel(1650000, range),
        '0.0% vs median',
      );
      expect(
        NegotiationPlaybook.vsMedianLabel(1000000, range),
        '-39.4% vs median',
      );
      expect(
        NegotiationPlaybook.vsMedianLabel(2300000, range),
        '+39.4% vs median',
      );
      expect(NegotiationPlaybook.ordinal(1), '1st');
      expect(NegotiationPlaybook.ordinal(2), '2nd');
      expect(NegotiationPlaybook.ordinal(3), '3rd');
      expect(NegotiationPlaybook.ordinal(4), '4th');
      expect(NegotiationPlaybook.ordinal(11), '11th');
      expect(NegotiationPlaybook.ordinal(12), '12th');
      expect(NegotiationPlaybook.ordinal(21), '21st');
    });

    test('anchorAdvice returns posture text for each band', () {
      final SalaryRange range = sampleInrRange;
      expect(
        NegotiationPlaybook.anchorAdvice(range: range, salary: 1000000),
        contains('below the sample minimum'),
      );
      expect(
        NegotiationPlaybook.anchorAdvice(range: range, salary: 1650000),
        contains('inside the sample band'),
      );
      expect(
        NegotiationPlaybook.anchorAdvice(range: range, salary: 2300000),
        contains('above the sample maximum'),
      );
    });
  });

  // ---------------------------------------------------------------------
  // Reusable card widgets
  // ---------------------------------------------------------------------
  group('Reusable M16 cards', () {
    testWidgets(
        'NegotiationGuideTipCard renders without bookmark control '
        'when onBookmarkToggle is null', (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        SingleChildScrollView(
          child: NegotiationGuideTipCard(tip: sampleMarketDataTip),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(AppIconButton), findsNothing);
      expect(find.text('Anchor on the market median'), findsOneWidget);
      expect(find.text(sampleMarketDataTip.description), findsOneWidget);
      expect(find.text(sampleMarketDataTip.suggestedScript), findsOneWidget);
      expect(find.text('Applies to: Engineer, Developer, Designer'),
          findsOneWidget);
      expect(find.byType(AppCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('NegotiationGuideTipCard bookmark button fires callback',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(_wrap(
        SingleChildScrollView(
          child: NegotiationGuideTipCard(
            tip: sampleTotalCompTip,
            onBookmarkToggle: () => taps++,
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await _tapKey(
        tester,
        const Key('neg-tip-bookmark-tip-total-comp'),
      );
      expect(taps, 1);
      expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('NegotiationMarketRangeCard shows median, band and badge',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        SingleChildScrollView(
          child: NegotiationMarketRangeCard(
            range: sampleInrRange,
            salary: 1650000,
            segmentLabel: 'Flutter Developer · Bengaluru · 3–5 years · '
                'Large (501–5,000)',
            showFxNote: true,
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(
        find.text(CurrencyFormatter.full(1650000, 'INR')),
        findsOneWidget,
      );
      final Finder fullBandFinder = find.textContaining('Full band: ');
      expect(fullBandFinder, findsOneWidget);
      final List<Text> fullBandTexts =
          tester.widgetList<Text>(fullBandFinder).toList();
      expect(fullBandTexts.single.data,
          contains(CurrencyFormatter.full(2200000, 'INR')));
      expect(find.byType(MarketIndicatorBadge), findsOneWidget);
      expect(find.textContaining('inside the sample band'), findsOneWidget);
      expect(find.textContaining(MarketBenchmark.fxSummary), findsOneWidget);
      expect(find.byType(SalaryRangeBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('NegotiationMarketRangeCard can hide FX note',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        SingleChildScrollView(
          child: NegotiationMarketRangeCard(
            range: sampleInrRange,
            salary: 1650000,
            segmentLabel: 'Test segment',
            showFxNote: false,
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text(MarketBenchmark.fxSummary), findsNothing);
      expect(find.byType(SalaryRangeBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('NegotiationPreparationCard reflects completion state',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(_wrap(
        NegotiationPreparationCard(
          item: sampleNegotiationPreparation.first,
          stepNumber: 1,
          isDone: true,
          onToggleDone: () => taps++,
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.byKey(const Key('neg-prep-toggle-prep-evidence')),
          findsOneWidget);
      expect(
          find.text(sampleNegotiationPreparation.first.prompt), findsOneWidget);
      await _tapKey(
        tester,
        const Key('neg-prep-toggle-prep-evidence'),
      );
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });
  });

  // ---------------------------------------------------------------------
  // NegotiationTipsScreen behavior
  // ---------------------------------------------------------------------
  group('NegotiationTipsScreen', () {
    testWidgets('renders hero, segment filters, range card, prep and tips',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const NegotiationTipsScreen()));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('neg-segment-card')), findsOneWidget);
      expect(find.byKey(const Key('neg-market-range-card')), findsOneWidget);
      expect(find.byKey(const Key('neg-prep-progress-card')), findsOneWidget);
      expect(find.byKey(const Key('neg-role-dropdown')), findsOneWidget);
      expect(find.byKey(const Key('neg-city-dropdown')), findsOneWidget);
      expect(find.byKey(const Key('neg-experience-dropdown')), findsOneWidget);
      expect(find.byKey(const Key('neg-size-dropdown')), findsOneWidget);
      expect(find.byKey(const Key('neg-currency-dropdown')), findsOneWidget);
      expect(find.byKey(const Key('neg-salary-field')), findsOneWidget);
      expect(find.byKey(const Key('neg-preset-below')), findsOneWidget);
      expect(find.byKey(const Key('neg-preset-median')), findsOneWidget);
      expect(find.byKey(const Key('neg-preset-above')), findsOneWidget);
      expect(find.byKey(const Key('neg-role-relevant-switch')), findsOneWidget);
      expect(
          find.byKey(const Key('neg-open-benchmark-button')), findsOneWidget);
      expect(find.byType(NegotiationPreparationCard), findsNWidgets(6));
      expect(find.byType(NegotiationGuideTipCard), findsNWidgets(3));
      for (final String id in <String>[
        'tip-market-data',
        'tip-total-comp',
        'tip-timing',
      ]) {
        expect(find.byKey(Key('neg-tip-card-$id')), findsOneWidget);
      }
      for (final String id in <String>[
        'prep-evidence',
        'prep-range',
        'prep-script',
        'prep-total-comp',
        'prep-timing',
        'prep-followup',
      ]) {
        expect(find.byKey(Key('neg-prep-card-$id')), findsOneWidget);
      }
      expect(find.text('₹16,50,000'), findsOneWidget);
      final String expectedSegment =
          '${sampleFlutterRole.title} · ${sampleBengaluru.city} · '
          '${sampleMidExperience.displayName} · ${sampleLarge.label}';
      expect(find.text(expectedSegment), findsOneWidget);
      expect(
        find.textContaining('Showing 3 of 3 bundled sample tips'),
        findsOneWidget,
      );
      expect(find.byType(AppTopBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('category chip filters tips and saved chip shows empty state',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const NegotiationTipsScreen()));
      await tester.pumpAndSettle();
      await _tapKey(tester, const Key('neg-filter-chip-research'));
      await tester.pumpAndSettle();
      expect(find.byType(NegotiationGuideTipCard), findsOneWidget);
      expect(
        find.byKey(const Key('neg-tip-card-tip-market-data')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Showing 1 of 3 bundled sample tips'),
        findsOneWidget,
      );
      await _tapKey(tester, const Key('neg-filter-chip-saved'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('neg-tips-empty-card')), findsOneWidget);
      expect(
        find.text('No bookmarked tips match the current filters yet. Tap a '
            'bookmark icon on any tip to save it here.'),
        findsOneWidget,
      );
      await _tapKey(tester, const Key('neg-reset-tips-filter-button'));
      await tester.pumpAndSettle();
      expect(find.byType(NegotiationGuideTipCard), findsNWidgets(3));
    });

    testWidgets('bookmark toggles persist to filter and snapshot callback',
        (WidgetTester tester) async {
      final List<Set<String>> recorded = <Set<String>>[];
      await tester.pumpWidget(_wrap(NegotiationTipsScreen(
        onSavedTipsChanged: (Set<String> snapshot) => recorded.add(snapshot),
      )));
      await tester.pumpAndSettle();
      expect(find.text('Saved (0)'), findsOneWidget);
      await _tapKey(
        tester,
        const Key('neg-tip-bookmark-tip-total-comp'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Saved (1)'), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
      expect(recorded.single, <String>{'tip-total-comp'});
      expect(
          () => recorded.single.add('tip-market-data'), throwsUnsupportedError);
      await _tapKey(tester, const Key('neg-filter-chip-saved'));
      await tester.pumpAndSettle();
      expect(find.byType(NegotiationGuideTipCard), findsOneWidget);
      expect(
        find.byKey(const Key('neg-tip-card-tip-total-comp')),
        findsOneWidget,
      );
      await _tapKey(
        tester,
        const Key('neg-tip-bookmark-tip-total-comp'),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('neg-tips-empty-card')), findsOneWidget);
      expect(find.text('Saved (0)'), findsOneWidget);
    });

    testWidgets('preparation toggles update progress and reset clears them',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const NegotiationTipsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('0 of 6 preparation steps complete'), findsOneWidget);
      expect(find.byKey(const Key('neg-prep-reset-button')), findsNothing);
      await _tapKey(tester, const Key('neg-prep-toggle-prep-evidence'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 6 preparation steps complete'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.byKey(const Key('neg-prep-reset-button')), findsOneWidget);
      await _tapKey(tester, const Key('neg-prep-reset-button'));
      await tester.pumpAndSettle();
      expect(find.text('0 of 6 preparation steps complete'), findsOneWidget);
      expect(find.byKey(const Key('neg-prep-reset-button')), findsNothing);
    });

    testWidgets('salary input validation and valid update',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const NegotiationTipsScreen()));
      await tester.pumpAndSettle();
      expect(_fieldValue(tester, const Key('neg-salary-field')), '1650000');
      await _enterFieldText(tester, const Key('neg-salary-field'), 'abc');
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid numeric salary'), findsOneWidget);
      await _enterFieldText(tester, const Key('neg-salary-field'), '1400000');
      await tester.pumpAndSettle();
      expect(_fieldValue(tester, const Key('neg-salary-field')), '1400000');
      expect(find.text('Enter a valid numeric salary'), findsNothing);
      expect(find.textContaining('₹14,00,000'), findsOneWidget);
    });

    testWidgets('band presets set the marker below, median or above band',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const NegotiationTipsScreen()));
      await tester.pumpAndSettle();
      await _tapKey(tester, const Key('neg-preset-below'));
      await tester.pumpAndSettle();
      expect(_fieldValue(tester, const Key('neg-salary-field')), '960000');
      expect(find.text('Below market'), findsOneWidget);
      expect(find.textContaining('₹9,60,000'), findsOneWidget);
      await _tapKey(tester, const Key('neg-preset-above'));
      await tester.pumpAndSettle();
      expect(_fieldValue(tester, const Key('neg-salary-field')), '2640000');
      expect(find.text('Above market'), findsOneWidget);
      expect(find.textContaining('₹26,40,000'), findsOneWidget);
      await _tapKey(tester, const Key('neg-preset-median'));
      await tester.pumpAndSettle();
      expect(_fieldValue(tester, const Key('neg-salary-field')), '1650000');
      expect(find.text('Market range'), findsOneWidget);
    });

    testWidgets('changing city switches display currency and converts salary',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const NegotiationTipsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('₹16,50,000'), findsOneWidget);
      await _selectDropdown(
        tester,
        const Key('neg-city-dropdown'),
        sampleLondon.city,
      );
      await tester.pumpAndSettle();
      final SalaryRange londonRange = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleLondon,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );
      expect(find.text(CurrencyFormatter.full(londonRange.median, 'GBP')),
          findsOneWidget);
      expect(find.text('₹16,50,000'), findsNothing);
      expect(_fieldValue(tester, const Key('neg-salary-field')), '15714');
      expect(tester.takeException(), isNull);
    });

    testWidgets('initialSalary and initialCategory and saved ids are honored',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const NegotiationTipsScreen(
        initialSalary: 1000000,
        initialCategory: 'compensation',
        initialSavedTipIds: <String>{'tip-total-comp', 'unknown-id'},
      )));
      await tester.pumpAndSettle();
      expect(_fieldValue(tester, const Key('neg-salary-field')), '1000000');
      expect(find.text('Below market'), findsOneWidget);
      expect(find.byType(NegotiationGuideTipCard), findsOneWidget);
      expect(
        find.byKey(const Key('neg-tip-card-tip-total-comp')),
        findsOneWidget,
      );
      expect(find.text('Saved (1)'), findsOneWidget);
      await _tapKey(tester, const Key('neg-filter-chip-saved'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('neg-tip-card-tip-total-comp')),
        findsOneWidget,
      );
    });

    testWidgets('initialCurrencyCode USD converts the range',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const NegotiationTipsScreen(
        initialCurrencyCode: 'USD',
      )));
      await tester.pumpAndSettle();
      final SalaryRange converted = NegotiationPlaybook.convertRange(
        sampleInrRange,
        'USD',
      );
      expect(
        find.text(CurrencyFormatter.full(converted.median, 'USD')),
        findsOneWidget,
      );
      expect(find.text('₹16,50,000'), findsNothing);
    });

    testWidgets('embedded mode omits AppTopBar', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(Scaffold(body: const NegotiationTipsScreen(embedded: true))),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppTopBar), findsNothing);
      expect(find.byKey(const Key('neg-scroll')), findsOneWidget);
      expect(find.byType(NegotiationPreparationCard), findsNWidgets(6));
      expect(tester.takeException(), isNull);
    });

    testWidgets('onOpenBenchmark hook fires from CTA',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(_wrap(NegotiationTipsScreen(
        onOpenBenchmark: () => taps++,
      )));
      await tester.pumpAndSettle();
      await _tapKey(tester, const Key('neg-open-benchmark-button'));
      expect(taps, 1);
    });
  });

  // ---------------------------------------------------------------------
  // Shell integration
  // ---------------------------------------------------------------------
  group('Shell integration', () {
    testWidgets('MainNavigationScreen keeps five tabs and pushes M16 from Home',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const MainNavigationScreen()));
      await tester.pumpAndSettle();
      expect(MainNavigationScreen.navItems.length, 5);
      expect(MainNavigationScreen.trendsIndex, 3);
      expect(find.byKey(const Key('neg-market-range-card')), findsNothing);
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-get-tips')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('neg-market-range-card')), findsOneWidget);
      expect(find.byKey(const Key('dashboard-tips-sheet')), findsNothing);
      expect(find.byType(NegotiationTipsScreen), findsOneWidget);
      await _tapVisible(tester, find.byType(BackButton).first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('neg-market-range-card')), findsNothing);
    });

    testWidgets('M16 Open full benchmark pops back to the Benchmark tab',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const MainNavigationScreen()));
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-get-tips')),
      );
      await tester.pumpAndSettle();
      await _tapKey(tester, const Key('neg-open-benchmark-button'));
      await tester.pumpAndSettle();
      expect(find.byType(NegotiationTipsScreen), findsNothing);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        MainNavigationScreen.benchmarkIndex,
      );
      expect(find.text('Explore market pay'), findsOneWidget);
    });

    testWidgets('standalone DashboardScreen still opens its tips sheet',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-get-tips')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-tips-sheet')), findsOneWidget);
      expect(find.byType(NegotiationTipsScreen), findsNothing);
    });

    testWidgets('BenchmarkScreen CTA opens NegotiationTipsScreen',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const BenchmarkScreen()));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('benchmark-open-negotiation-tips-button')),
        findsOneWidget,
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-open-negotiation-tips-button')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NegotiationTipsScreen), findsOneWidget);
      expect(find.byKey(const Key('neg-segment-card')), findsOneWidget);
      expect(find.byType(AppTopBar), findsOneWidget);
      expect(find.text('Sample tips, pay bands & preparation'), findsOneWidget);
    });

    testWidgets('BenchmarkScreen onOpenNegotiationTips override is honored',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(_wrap(BenchmarkScreen(
        onOpenNegotiationTips: () => taps++,
      )));
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-open-negotiation-tips-button')),
      );
      expect(taps, 1);
      expect(find.byType(NegotiationTipsScreen), findsNothing);
    });
  });

  // ---------------------------------------------------------------------
  // Overflow and theme sweeps
  // ---------------------------------------------------------------------
  group('Overflow sweeps', () {
    final List<Size> sizes = <Size>[
      const Size(320, 568),
      const Size(360, 640),
      const Size(640, 360),
      const Size(840, 500),
      const Size(1280, 800),
    ];

    testWidgets('no overflow across sizes and themes',
        (WidgetTester tester) async {
      for (final Size size in sizes) {
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark
        ]) {
          final ScrollController controller = ScrollController();
          _setViewSize(tester, size);
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              darkTheme: theme,
              home: NegotiationTipsScreen(
                scrollController: controller,
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (int i = 0; i < 10; i++) {
            await tester.drag(
              find.byKey(const Key('neg-scroll')),
              const Offset(0, -400),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
          if (controller.hasClients) {
            controller.jumpTo(controller.position.maxScrollExtent);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
          controller.dispose();
        }
      }
      expect(true, isTrue);
    });
  });
}
