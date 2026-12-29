import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/main.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/dashboard_screen.dart';
import 'package:salary_scope/screens/login_screen.dart';
import 'package:salary_scope/screens/main_navigation_screen.dart';
import 'package:salary_scope/screens/onboarding_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget home, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    home: home,
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

void _setViewSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('CurrencyFormatter', () {
    test('formats full INR amounts with lakh/crore grouping', () {
      expect(CurrencyFormatter.full(1650000, 'INR'), '₹16,50,000');
      expect(CurrencyFormatter.full(1520000, 'INR'), '₹15,20,000');
      expect(CurrencyFormatter.full(950, 'INR'), '₹950');
      expect(CurrencyFormatter.full(-1650000, 'INR'), '-₹16,50,000');
    });

    test('formats full western amounts with thousand grouping', () {
      expect(CurrencyFormatter.full(148000, 'USD'), '\$148,000');
      expect(CurrencyFormatter.full(78000, 'GBP'), '£78,000');
      expect(CurrencyFormatter.full(1234567, 'EUR'), '€1,234,567');
    });

    test('formats compact amounts for INR and western currencies', () {
      expect(CurrencyFormatter.compact(1640000, 'INR'), '₹16.4L');
      expect(CurrencyFormatter.compact(1520000, 'INR'), '₹15.2L');
      expect(CurrencyFormatter.compact(12000000, 'INR'), '₹1.2Cr');
      expect(CurrencyFormatter.compact(10000000, 'INR'), '₹1Cr');
      expect(CurrencyFormatter.compact(45000, 'INR'), '₹45K');
      expect(CurrencyFormatter.compact(203000, 'USD'), '\$203K');
      expect(CurrencyFormatter.compact(1500000, 'USD'), '\$1.5M');
      expect(CurrencyFormatter.compact(78000, 'GBP'), '£78K');
      expect(CurrencyFormatter.compact(500, 'USD'), '\$500');
    });
  });

  group('DashboardScreen.ordinal', () {
    test('formats English ordinal suffixes correctly', () {
      expect(DashboardScreen.ordinal(1), '1st');
      expect(DashboardScreen.ordinal(2), '2nd');
      expect(DashboardScreen.ordinal(3), '3rd');
      expect(DashboardScreen.ordinal(4), '4th');
      expect(DashboardScreen.ordinal(11), '11th');
      expect(DashboardScreen.ordinal(12), '12th');
      expect(DashboardScreen.ordinal(13), '13th');
      expect(DashboardScreen.ordinal(21), '21st');
      expect(DashboardScreen.ordinal(22), '22nd');
      expect(DashboardScreen.ordinal(23), '23rd');
      expect(DashboardScreen.ordinal(38), '38th');
    });
  });

  group('SalaryRangeBar', () {
    testWidgets('renders min, median and max compact labels', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: SalaryRangeBar(
                range: sampleInrRange,
                markerValue: 1640000,
              ),
            ),
          ),
        ),
      );

      expect(find.text('₹12L'), findsOneWidget);
      expect(find.text('₹16.5L'), findsOneWidget);
      expect(find.text('₹22L'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('clamps out-of-range markers without overflow', (tester) async {
      _setViewSize(tester, const Size(320, 400));
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(8),
              child: Column(
                children: <Widget>[
                  SalaryRangeBar(
                    range: sampleInrRange,
                    markerValue: 99999999,
                    onDark: true,
                  ),
                  SalaryRangeBar(
                    range: sampleUsdRange,
                    markerValue: -50,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('DashboardScreen sections', () {
    testWidgets(
      'renders welcome, salary overview, quick actions, shortcuts and activity',
      (WidgetTester tester) async {
        _setViewSize(tester, const Size(390, 844));
        await tester.pumpWidget(_wrap(const DashboardScreen()));
        await tester.pumpAndSettle();

        // Standalone DashboardScreen renders Home chrome only; bottom nav is
        // owned by MainNavigationScreen (M10).
        expect(find.byType(AppBottomNav), findsNothing);
        expect(find.byType(AppNavigationRail), findsNothing);
        expect(find.byType(AppTopBar), findsOneWidget);

        // 1. Welcome section.
        expect(
            find.byKey(const Key('dashboard-welcome-section')), findsOneWidget);
        expect(find.text('Welcome back, Arjun'), findsOneWidget);
        expect(
          find.text('Here is your salary snapshot for today.'),
          findsOneWidget,
        );
        expect(find.text('Bengaluru'), findsOneWidget);
        expect(find.text('Sample data'), findsOneWidget);

        // 2. Salary overview.
        expect(find.text('Salary overview'), findsOneWidget);
        expect(
            find.byKey(const Key('dashboard-overview-card')), findsOneWidget);
        expect(find.text('₹16,50,000'), findsOneWidget);
        expect(find.text('Competitive'), findsOneWidget);
        expect(find.text('Confidence High'), findsOneWidget);
        expect(find.text('Base pay'), findsOneWidget);
        expect(find.text('Market rank'), findsOneWidget);
        expect(find.text('38th'), findsOneWidget);

        // 3. Quick actions.
        expect(find.text('Quick actions'), findsOneWidget);
        expect(find.text('Check pay'), findsOneWidget);
        expect(find.text('Add salary'), findsOneWidget);
        expect(find.text('Get tips'), findsOneWidget);
        expect(find.text('Market ranges'), findsOneWidget);

        // 4. Navigation shortcuts.
        expect(find.text('Navigation shortcuts'), findsOneWidget);
        expect(find.text('Benchmark explorer'), findsOneWidget);
        expect(find.text('Compare offers'), findsWidgets);
        expect(find.text('Market trends'), findsOneWidget);
        expect(find.text('Negotiation guide'), findsOneWidget);
        expect(find.text('Saved salary entries'), findsOneWidget);
        expect(find.text('Profile & privacy'), findsOneWidget);

        // 5. Recent activity from bundled local sample entries.
        expect(find.text('Recent activity'), findsOneWidget);
        expect(
          find.text('4 sample records · Stored on this device'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('dashboard-activity-item-entry-001')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('dashboard-activity-item-entry-002')),
          findsOneWidget,
        );
        expect(find.text('Senior Backend Engineer'), findsNWidgets(2));
        expect(find.text('Product Designer'), findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('custom userName, greeting and benchmark are reflected',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          DashboardScreen(
            userName: 'Priya Sharma',
            greeting: 'Good morning',
            benchmark: sampleBenchmarkResult.copyWith(
              percentile: 82,
              entry: sampleBackendEntry,
              range: sampleUsdRange,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Good morning, Priya Sharma'), findsOneWidget);
      expect(find.text('PS'), findsOneWidget);
      expect(find.text('\$148,000'), findsOneWidget);
      expect(find.text('82nd'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('DashboardScreen interactions', () {
    testWidgets('salary overview CTA and Check pay open breakdown sheet',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-overview-cta')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('dashboard-detail-sheet')),
        findsOneWidget,
      );
      expect(find.text('Salary breakdown'), findsOneWidget);
      expect(find.text('₹15,20,000'), findsOneWidget); // base salary
      expect(find.text('₹1,20,000'), findsOneWidget); // bonus
      expect(find.text('₹16,40,000'), findsOneWidget); // total comp
      expect(tester.takeException(), isNull);

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-sheet-close-button')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-detail-sheet')), findsNothing);

      // Quick action "Check pay" opens the same breakdown.
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-check-pay')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-detail-sheet')), findsOneWidget);
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-sheet-close-button')),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('onViewBenchmark overrides default detail sheet',
        (WidgetTester tester) async {
      SalaryEntry? viewed;
      await tester.pumpWidget(
        _wrap(
          DashboardScreen(onViewBenchmark: (SalaryEntry e) => viewed = e),
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-check-pay')),
      );
      await tester.pumpAndSettle();

      expect(viewed, isNotNull);
      expect(viewed!.role.title, 'Flutter Developer');
      expect(find.byKey(const Key('dashboard-detail-sheet')), findsNothing);
    });

    testWidgets('Add salary prepends local entry and updates count',
        (WidgetTester tester) async {
      int addCalls = 0;
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(DashboardScreen(onAddSalary: () => addCalls++)),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-add-salary')),
      );
      await tester.pumpAndSettle();

      expect(addCalls, 1);
      expect(
        find.byKey(const Key('dashboard-activity-item-local-added-1')),
        findsOneWidget,
      );
      expect(
        find.text('5 sample records · Stored on this device'),
        findsOneWidget,
      );
      expect(find.textContaining('Added a local sample entry'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // A second tap cycles sample templates deterministically.
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-add-salary')),
      );
      await tester.pumpAndSettle();
      expect(addCalls, 2);
      expect(
        find.text('6 sample records · Stored on this device'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('recent activity tap opens sheet or calls onActivityTap',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-activity-item-entry-002')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('dashboard-detail-sheet')), findsOneWidget);
      expect(
        find.textContaining('Senior Backend Engineer'),
        findsWidgets,
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-sheet-close-button')),
      );
      await tester.pumpAndSettle();

      SalaryEntry? tapped;
      await tester.pumpWidget(
        _wrap(
          DashboardScreen(
            key: const Key('second-dashboard'),
            onActivityTap: (SalaryEntry e) => tapped = e,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-activity-item-entry-001')),
      );
      await tester.pumpAndSettle();
      expect(tapped?.id, 'entry-001');
      expect(find.byKey(const Key('dashboard-detail-sheet')), findsNothing);
    });

    testWidgets('Get tips opens tips bottom sheet and Saved opens saved sheet',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pumpAndSettle();

      // Quick action Get tips -> tips bottom sheet with shared tip cards.
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-get-tips')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-tips-sheet')), findsOneWidget);
      expect(find.text('Negotiation tips'), findsOneWidget);
      expect(find.text('Anchor on the market median'), findsOneWidget);
      expect(find.byType(SelectableText), findsNWidgets(3));
      expect(tester.takeException(), isNull);

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-tips-close-button')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-tips-sheet')), findsNothing);

      // Saved shortcut opens saved sheet.
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-shortcut-saved')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-saved-sheet')), findsOneWidget);
      expect(find.text('Saved salary entries'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('custom navigation callbacks take precedence over defaults',
        (WidgetTester tester) async {
      int benchmarkTaps = 0;
      int tipTaps = 0;
      int savedTaps = 0;
      int profileTaps = 0;
      int compareTaps = 0;
      int trendsTaps = 0;

      await tester.pumpWidget(
        _wrap(
          DashboardScreen(
            onOpenBenchmark: () => benchmarkTaps++,
            onOpenNegotiationTips: () => tipTaps++,
            onOpenSaved: () => savedTaps++,
            onOpenProfile: () => profileTaps++,
            onOpenCompare: () => compareTaps++,
            onOpenTrends: () => trendsTaps++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-market-ranges')),
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-get-tips')),
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-shortcut-saved')),
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-shortcut-profile')),
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-shortcut-compare')),
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-shortcut-trends')),
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-welcome-avatar')),
      );

      expect(benchmarkTaps, 1);
      expect(tipTaps, 1);
      expect(savedTaps, 1);
      expect(profileTaps, 2); // shortcut + welcome avatar
      expect(compareTaps, 1);
      expect(trendsTaps, 1);
      expect(find.byKey(const Key('dashboard-tips-sheet')), findsNothing);
      expect(find.byKey(const Key('dashboard-home-scroll')), findsOneWidget);
    });
  });

  group('DashboardScreen theming and responsiveness', () {
    testWidgets('dark theme styles welcome title and opens sheets cleanly',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const DashboardScreen(), theme: AppTheme.dark),
      );
      await tester.pumpAndSettle();

      final Text welcome =
          tester.widget<Text>(find.text('Welcome back, Arjun'));
      expect(welcome.style?.color, AppColors.white);

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-overview-cta')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-sheet-close-button')),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-quick-get-tips')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-tips-sheet')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-tips-close-button')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow across phones, landscape and wide viewports',
        (WidgetTester tester) async {
      const List<Size> sizes = <Size>[
        Size(320, 568),
        Size(360, 640),
        Size(640, 360),
        Size(840, 500),
        Size(1280, 800),
      ];

      addTearDown(tester.view.reset);
      for (final Size size in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark
        ]) {
          await tester.pumpWidget(
            _wrap(const DashboardScreen(), theme: theme),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Home overflow at $size (${theme.brightness})',
          );

          // Open and close the detail bottom sheet at this size too.
          await _tapVisible(
            tester,
            find.byKey(const Key('dashboard-overview-cta')),
          );
          await tester.pumpAndSettle();
          expect(
            find.byKey(const Key('dashboard-detail-sheet')),
            findsOneWidget,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'Detail sheet at $size (${theme.brightness})',
          );
          await _tapVisible(
            tester,
            find.byKey(const Key('dashboard-sheet-close-button')),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    });
  });

  group('SalaryScopeApp integration', () {
    testWidgets(
      'flows Splash -> Onboarding -> Login -> MainNavigationScreen -> Sign out',
      (WidgetTester tester) async {
        _setViewSize(tester, const Size(390, 844));
        await tester.pumpWidget(
          const SalaryScopeApp(
            splashDuration: Duration(milliseconds: 100),
          ),
        );

        await tester.pump(const Duration(milliseconds: 150));
        await tester.pumpAndSettle();
        expect(find.byType(OnboardingScreen), findsOneWidget);

        await tester.tap(find.byKey(const Key('onboarding-skip-button')));
        await tester.pumpAndSettle();
        expect(find.byType(LoginScreen), findsOneWidget);

        await _tapVisible(
          tester,
          find.byKey(const Key('login-fill-demo-button')),
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('login-submit-button')),
        );
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsNothing);
        expect(find.byType(MainNavigationScreen), findsOneWidget);
        expect(find.byType(DashboardScreen), findsOneWidget);
        expect(find.byType(AppBottomNav), findsOneWidget);
        expect(find.text('Welcome back, Arjun'), findsOneWidget);

        // Switch through shell tabs, then sign out from Profile tab.
        for (final String label in <String>[
          'Benchmark',
          'Compare',
          'Trends',
          'Profile',
        ]) {
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'shell tab $label');
        }

        await _tapVisible(
          tester,
          find.byKey(const Key('profile-sign-out-button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(MainNavigationScreen), findsNothing);
        expect(find.byType(DashboardScreen), findsNothing);
        expect(find.byType(LoginScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('DashboardScreen segment filters', () {
    Future<void> selectFilterOption(
      WidgetTester tester,
      Key outerKey,
      String optionLabel,
    ) async {
      await _tapVisible(tester, find.byKey(outerKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text(optionLabel).last);
      await tester.pumpAndSettle();
    }

    testWidgets('renders the four segment filters with All selected',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('dashboard-role-dropdown')), findsOneWidget);
      expect(find.byKey(const Key('dashboard-city-dropdown')), findsOneWidget);
      expect(
        find.byKey(const Key('dashboard-experience-dropdown')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('dashboard-size-dropdown')), findsOneWidget);
      expect(
        find.byKey(const Key('dashboard-reset-filters-button')),
        findsOneWidget,
      );
      expect(
        find.text('4 sample records · Stored on this device'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-001')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-002')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-003')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-004')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('role filter updates the recent activity list',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pumpAndSettle();

      await selectFilterOption(
        tester,
        const Key('dashboard-role-dropdown'),
        'Senior Backend Engineer',
      );

      expect(
        find.text('2 sample records · Stored on this device'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-002')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-004')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-001')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-003')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('city filter updates the recent activity list',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pumpAndSettle();

      await selectFilterOption(
        tester,
        const Key('dashboard-city-dropdown'),
        'London',
      );

      expect(
        find.text('1 sample records · Stored on this device'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-003')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-001')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('experience filter updates the recent activity list',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pumpAndSettle();

      await selectFilterOption(
        tester,
        const Key('dashboard-experience-dropdown'),
        '6–10 years',
      );

      expect(
        find.text('1 sample records · Stored on this device'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-002')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-001')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('company size filter updates the recent activity list',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pumpAndSettle();

      await selectFilterOption(
        tester,
        const Key('dashboard-size-dropdown'),
        'Large (501–5,000)',
      );

      expect(
        find.text('1 sample records · Stored on this device'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-001')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-002')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('reset restores the All defaults', (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pumpAndSettle();

      await selectFilterOption(
        tester,
        const Key('dashboard-role-dropdown'),
        'Senior Backend Engineer',
      );
      expect(
        find.text('2 sample records · Stored on this device'),
        findsOneWidget,
      );

      await _tapVisible(
        tester,
        find.byKey(const Key('dashboard-reset-filters-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('4 sample records · Stored on this device'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-001')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-002')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-003')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-activity-item-entry-004')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
