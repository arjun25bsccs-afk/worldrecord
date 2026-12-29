import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/benchmark_screen.dart';
import 'package:salary_scope/screens/compare_screen.dart';
import 'package:salary_scope/screens/main_navigation_screen.dart';
import 'package:salary_scope/screens/profile_screen.dart';
import 'package:salary_scope/screens/trends_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/benchmark_form_validators.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/utils/market_benchmark.dart';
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

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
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

Future<void> _tapNavLabel(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).first);
  await tester.pumpAndSettle();
}

void main() {
  group('MarketBenchmark offline sample math', () {
    test('default segment reproduces sampleInrRange exactly', () {
      final SalaryRange range = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
      );
      expect(range.min, sampleInrRange.min);
      expect(range.median, sampleInrRange.median);
      expect(range.max, sampleInrRange.max);
      expect(range.currency, 'INR');
      expect(range.sampleSize, sampleInrRange.sampleSize);
    });

    test('location currencies and experience/size multipliers behave sensibly',
        () {
      expect(MarketBenchmark.currencyForLocation(sampleBengaluru), 'INR');
      expect(MarketBenchmark.currencyForLocation(sampleLondon), 'GBP');
      expect(MarketBenchmark.currencyForLocation(sampleRemoteGlobal), 'USD');

      final SalaryRange junior = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleEntryExperience,
      );
      final SalaryRange lead = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleLeadExperience,
      );
      final SalaryRange startup = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        companySize: sampleStartup,
      );
      final SalaryRange enterprise = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        companySize: sampleEnterprise,
      );

      expect(junior.median, lessThan(sampleInrRange.median));
      expect(lead.median, greaterThan(sampleInrRange.median));
      expect(startup.median, lessThan(sampleInrRange.median));
      expect(enterprise.median, greaterThan(sampleInrRange.median));
      for (final SalaryRange r in <SalaryRange>[
        junior,
        lead,
        startup,
        enterprise
      ]) {
        expect(r.min, lessThan(r.median));
        expect(r.median, lessThan(r.max));
        expect(r.sampleSize, inInclusiveRange(12, 280));
      }
    });

    test('offline FX conversion is deterministic and round-trips', () {
      expect(MarketBenchmark.convert(840, 'INR', 'USD'), closeTo(10, 0.001));
      expect(MarketBenchmark.convert(10, 'USD', 'INR'), closeTo(840, 0.001));
      expect(MarketBenchmark.convert(100, 'GBP', 'GBP'), 100);

      final double usd = MarketBenchmark.convert(1650000, 'INR', 'USD');
      final double roundTrip = MarketBenchmark.convert(usd, 'USD', 'INR');
      expect(roundTrip, closeTo(1650000, 0.001));
    });

    test('percentile and resultFor stay consistent and clamped', () {
      final BenchmarkResult medianResult = MarketBenchmark.resultFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        pay: 1650000,
      );
      expect(medianResult.percentile, 50);
      expect(medianResult.position, BenchmarkPosition.competitive);
      expect(medianResult.differenceFromMedian, 0);
      expect(medianResult.confidence, 'high');

      final BenchmarkResult highResult = MarketBenchmark.resultFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        pay: 99000000,
      );
      expect(highResult.percentile, lessThanOrEqualTo(99));
      expect(highResult.position, BenchmarkPosition.aboveMarket);
      expect(highResult.tipsForRole(), isNotEmpty);
    });

    test('trendSeries is deterministic, bounded and ends at current median',
        () {
      for (final int months in <int>[6, 12, 36]) {
        final List<SalaryTrendPoint> a = MarketBenchmark.trendSeries(
          role: sampleFlutterRole,
          location: sampleBengaluru,
          months: months,
        );
        final List<SalaryTrendPoint> b = MarketBenchmark.trendSeries(
          role: sampleFlutterRole,
          location: sampleBengaluru,
          months: months,
        );
        final SalaryRange current = MarketBenchmark.rangeFor(
          role: sampleFlutterRole,
          location: sampleBengaluru,
        );

        expect(a.length, months == 6 ? 6 : 12);
        expect(a.last.median, current.median);
        expect(a.last.label, b.last.label);
        for (int i = 0; i < a.length; i++) {
          expect(a[i].label, b[i].label);
          expect(a[i].median, closeTo(b[i].median, 0.0001));
          expect(a[i].median, greaterThan(0));
        }
        expect(MarketBenchmark.changePercent(a), greaterThan(0));
      }
    });
  });

  group('MainNavigationScreen shell and navigation', () {
    testWidgets('navItems exposes the five required destinations in order', (
      WidgetTester tester,
    ) async {
      expect(
          MainNavigationScreen.navItems.map((AppNavItem e) => e.label).toList(),
          <String>['Home', 'Benchmark', 'Compare', 'Trends', 'Profile']);
    });

    testWidgets(
        'compact shell shows AppBottomNav, switches all five tabs and reports indices',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      final List<int> events = <int>[];
      await tester.pumpWidget(
        _wrap(MainNavigationScreen(onDestinationSelected: events.add)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBottomNav), findsOneWidget);
      expect(find.byType(AppNavigationRail), findsNothing);
      expect(find.byType(AppTopBar), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );

      for (int i = 1; i < MainNavigationScreen.navItems.length; i++) {
        final String label = MainNavigationScreen.navItems[i].label;
        await _tapNavLabel(tester, label);
        expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          i,
          reason: 'after tapping $label',
        );
        expect(tester.takeException(), isNull);
      }

      expect(events, <int>[1, 2, 3, 4]);
      expect(find.byType(ProfileScreen), findsOneWidget);

      await _tapNavLabel(tester, 'Home');
      expect(find.text('Welcome back, Arjun'), findsOneWidget);
      expect(events, <int>[1, 2, 3, 4, 0]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('IndexedStack preserves scroll, inputs, dropdowns and switches',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const MainNavigationScreen()));
      await tester.pumpAndSettle();

      // 1. Scroll Home down.
      final ScrollController homeController = tester
          .widget<SingleChildScrollView>(
              find.byKey(const Key('dashboard-home-scroll')))
          .controller!;
      await tester.drag(
        find.byKey(const Key('dashboard-home-scroll')),
        const Offset(0, -260),
      );
      await tester.pumpAndSettle();
      final double homeOffset = homeController.offset;
      expect(homeOffset, greaterThan(0));

      // 2. Benchmark: custom salary + company size filter.
      await _tapNavLabel(tester, 'Benchmark');
      await _enterFieldText(
        tester,
        const Key('benchmark-salary-field'),
        '2400000',
      );
      await _selectDropdown(
        tester,
        const Key('benchmark-size-dropdown'),
        sampleEnterprise.label,
      );

      // 3. Compare: edit Offer B base.
      await _tapNavLabel(tester, 'Compare');
      await _enterFieldText(
        tester,
        const Key('compare-b-base'),
        '2500000',
      );

      // 4. Profile: toggle anonymous sharing ON, alerts OFF.
      await _tapNavLabel(tester, 'Profile');
      await _tapVisible(
        tester,
        find.byKey(const Key('profile-sharing-switch')),
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('profile-alerts-switch')),
      );

      // Now return to earlier tabs and verify state persisted.
      await _tapNavLabel(tester, 'Home');
      expect(homeController.offset, closeTo(homeOffset, 0.5));

      await _tapNavLabel(tester, 'Benchmark');
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('benchmark-salary-field')),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        '2400000',
      );

      await _tapNavLabel(tester, 'Compare');
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('compare-b-base')),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        '2500000',
      );

      await _tapNavLabel(tester, 'Profile');
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('profile-sharing-switch')),
            )
            .value,
        isTrue,
      );
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('profile-alerts-switch')),
            )
            .value,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('re-tapping the active tab scrolls its content back to top',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const MainNavigationScreen()));
      await tester.pumpAndSettle();

      await tester.drag(
        find.byKey(const Key('dashboard-home-scroll')),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      final ScrollController controller = tester
          .widget<SingleChildScrollView>(
              find.byKey(const Key('dashboard-home-scroll')))
          .controller!;
      expect(controller.offset, greaterThan(0));

      await _tapNavLabel(tester, 'Home');
      await tester.pumpAndSettle();
      expect(controller.offset, closeTo(0, 0.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Home shortcuts and Benchmark CTA jump across shell tabs',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const MainNavigationScreen()));
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-market-ranges')),
      );
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        MainNavigationScreen.benchmarkIndex,
      );
      expect(find.text('Explore market pay'), findsOneWidget);

      // Benchmark CTA -> Compare tab.
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-compare-cta')),
      );
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        MainNavigationScreen.compareIndex,
      );
      expect(find.text('Compare two packages'), findsOneWidget);

      await _tapNavLabel(tester, 'Home');
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-shortcut-compare')),
      );
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        MainNavigationScreen.compareIndex,
      );

      await _tapNavLabel(tester, 'Home');
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-shortcut-trends')),
      );
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        MainNavigationScreen.trendsIndex,
      );
      expect(find.byKey(const Key('trends-bar-chart')), findsOneWidget);

      await _tapNavLabel(tester, 'Home');
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-welcome-avatar')),
      );
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        MainNavigationScreen.profileIndex,
      );
      expect(find.text('Your demo profile'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide and extended layouts use AppNavigationRail from navItems',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(1000, 720));
      await tester.pumpWidget(_wrap(const MainNavigationScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(AppNavigationRail), findsOneWidget);
      expect(find.byType(AppBottomNav), findsNothing);
      expect(
          tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isFalse);

      await _tapNavLabel(tester, 'Compare');
      expect(
        tester
            .widget<NavigationRail>(find.byType(NavigationRail))
            .selectedIndex,
        2,
      );
      expect(find.text('Compare two packages'), findsOneWidget);
      expect(tester.takeException(), isNull);

      _setViewSize(tester, const Size(1280, 800));
      await tester.pumpWidget(_wrap(const MainNavigationScreen()));
      await tester.pumpAndSettle();
      expect(
          tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isTrue);
      expect(find.byType(AppBottomNav), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('BenchmarkScreen interactions', () {
    testWidgets('filters, salary input validation and local snapshot save work',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      expect(find.text(CurrencyFormatter.full(1650000, 'INR')), findsWidgets);
      expect(find.text('Competitive'), findsWidgets);

      // Change experience to 6-10 years -> median increases.
      await _selectDropdown(
        tester,
        const Key('benchmark-experience-dropdown'),
        sampleSeniorExperience.displayName,
      );
      final double expectedSeniorMedian = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleSeniorExperience,
      ).median;
      expect(
        find.text(CurrencyFormatter.full(expectedSeniorMedian, 'INR')),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);

      // Custom salary above median -> Above market.
      await _enterFieldText(
        tester,
        const Key('benchmark-salary-field'),
        '5000000',
      );
      expect(find.text('Above market'), findsWidgets);
      expect(find.text('Below market'), findsNothing);

      // Invalid salary -> form error text, no crash, retains valid previous state.
      await _enterFieldText(
        tester,
        const Key('benchmark-salary-field'),
        'abc',
      );
      expect(
        find.text(BenchmarkFormValidators.salaryInvalidMessage),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // Location change to a different currency replaces invalid pay with the
      // new market's median so currency and amount never mismatch.
      await _selectDropdown(
        tester,
        const Key('benchmark-location-dropdown'),
        sampleLondon.city,
      );
      final double expectedLondonMedian = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleLondon,
        experience: sampleSeniorExperience,
      ).median;
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('benchmark-salary-field')),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        expectedLondonMedian.round().toString(),
      );
      expect(
        find.text(BenchmarkFormValidators.salaryInvalidMessage),
        findsNothing,
      );
      expect(tester.takeException(), isNull);

      // Save snapshot increments local counter and shows snackbar.
      await _tapVisible(
        tester,
        find.byKey(const Key('benchmark-save-button')),
      );
      expect(find.text('Saved (1)'), findsOneWidget);
      expect(
        find.text('Benchmark snapshot saved locally (demo only).'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('CompareScreen interactions', () {
    testWidgets(
        'editing amounts updates winner, validates, converts FX and swaps',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: CompareScreen())),
      );
      await tester.pumpAndSettle();

      // Defaults: A = 16,40,000, B = 21,50,000 -> diff 5,10,000.
      expect(find.text('Offer B leads'), findsOneWidget);
      expect(find.text('₹5,10,000'), findsOneWidget);

      // Lower Offer B base so Offer A leads.
      await _enterFieldText(
        tester,
        const Key('compare-b-base'),
        '1000000',
      );
      expect(find.text('Offer A leads'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Invalid input shows inline error without corrupting winner.
      await _enterFieldText(
        tester,
        const Key('compare-b-base'),
        '-50',
      );
      expect(find.text('Enter a valid amount (0 or more)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Restore valid value and switch display currency to USD.
      await _enterFieldText(
        tester,
        const Key('compare-b-base'),
        '2150000',
      );
      await _selectDropdown(
        tester,
        const Key('compare-currency-dropdown'),
        'USD',
      );
      final double aUsd = MarketBenchmark.convert(1640000, 'INR', 'USD');
      final double expectedDiff = (2150000 + 200000 + 150000 - 1640000) / 84.0;
      expect(aUsd, closeTo(19523.8, 0.1));
      expect(
        find.text(CurrencyFormatter.full(expectedDiff.roundToDouble(), 'USD')),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);

      // Give Offer B a distinct role, then swap -> Offer A holds Offer B's data.
      await _selectDropdown(
        tester,
        const Key('compare-b-role'),
        sampleBackendRole.title,
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('compare-swap-button')),
      );
      expect(find.text('Offer A leads'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('compare-a-role')),
          matching: find.text(sampleBackendRole.title),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('TrendsScreen interactions', () {
    testWidgets('horizon segments, role and location filters update chart',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: TrendsScreen())),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TrendBarChart), findsOneWidget);
      expect(find.byKey(const Key('trend-bar-0')), findsOneWidget);
      expect(find.byKey(const Key('trend-bar-11')), findsOneWidget);
      expect(find.byKey(const Key('trend-bar-6')), findsOneWidget);

      // Switch to 6M -> only 6 bars (indices 0..5).
      await _tapVisible(tester, find.text('6M'));
      expect(find.byKey(const Key('trend-bar-5')), findsOneWidget);
      expect(find.byKey(const Key('trend-bar-6')), findsNothing);

      // Switch to 3Y -> 12 quarterly bars.
      await _tapVisible(tester, find.text('3Y'));
      expect(find.byKey(const Key('trend-bar-11')), findsOneWidget);

      // Change role -> current median changes.
      final String originalMedianText = tester
          .widget<Text>(find.byKey(const Key('trends-current-median')))
          .data!;
      await _selectDropdown(
        tester,
        const Key('trends-role-dropdown'),
        sampleBackendRole.title,
      );
      final String updatedMedianText = tester
          .widget<Text>(find.byKey(const Key('trends-current-median')))
          .data!;
      expect(updatedMedianText, isNot(originalMedianText));

      // Change location -> GBP symbol appears.
      await _selectDropdown(
        tester,
        const Key('trends-location-dropdown'),
        'London',
      );
      expect(updatedMedianText, isNot(equals(null)));
      expect(
        find.textContaining('Annual GBP'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('ProfileScreen interactions', () {
    testWidgets('preferences, currency preview, reset and sign out work',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      int signOuts = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: ProfileScreen(onSignOut: () => signOuts++),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Arjun'), findsOneWidget);
      expect(find.text(ProfileScreen.demoEmail), findsOneWidget);

      // Change preferred currency -> preview updates.
      await _selectDropdown(
        tester,
        const Key('profile-currency-dropdown'),
        'USD',
      );
      expect(find.textContaining('Sample median preview: \$'), findsOneWidget);

      // Toggle switches and reset to defaults.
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
        find.byKey(const Key('profile-reset-button')),
      );
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('profile-sharing-switch')),
            )
            .value,
        isFalse,
      );
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('profile-alerts-switch')),
            )
            .value,
        isTrue,
      );
      expect(find.textContaining('Sample median preview: ₹'), findsOneWidget);

      // Let the reset snackbar finish its display so it doesn't cover Sign out.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('profile-sign-out-button')),
      );
      expect(signOuts, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('MainNavigationScreen theming and responsiveness', () {
    testWidgets('dark theme renders all five tabs with proper text colors',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const MainNavigationScreen(), theme: AppTheme.dark),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back, Arjun'), findsOneWidget);
      final Text welcome =
          tester.widget<Text>(find.text('Welcome back, Arjun'));
      expect(welcome.style?.color, AppColors.white);

      for (final String label in <String>[
        'Benchmark',
        'Compare',
        'Trends',
        'Profile',
        'Home',
      ]) {
        await _tapNavLabel(tester, label);
        expect(tester.takeException(), isNull, reason: 'dark tab $label');
      }

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-notifications-button')),
      );
      expect(find.text('No new notifications in sample data.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'zero overflow across phone, landscape, tablet and desktop viewports on all tabs',
        (WidgetTester tester) async {
      const List<Size> sizes = <Size>[
        Size(320, 568),
        Size(360, 640),
        Size(640, 360),
        Size(840, 500),
        Size(1280, 800),
      ];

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
          expect(
            tester.takeException(),
            isNull,
            reason: 'Home at $size (${theme.brightness})',
          );

          // Switch through each destination via shell API to verify bodies.
          for (int i = 1; i < MainNavigationScreen.navItems.length; i++) {
            final String label = MainNavigationScreen.navItems[i].label;
            await tester.tap(find.text(label).first);
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: '$label at $size (${theme.brightness})',
            );
          }
        }
      }
    });
  });
}
