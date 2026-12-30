import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/benchmark_detail_screen.dart';
import 'package:salary_scope/screens/benchmark_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/utils/market_benchmark.dart';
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

String _rowValue(WidgetTester tester, Key key) {
  return tester
      .widget<Text>(
        find
            .descendant(
              of: find.byKey(key),
              matching: find.byType(Text),
            )
            .last,
      )
      .data!;
}

String _titleText(WidgetTester tester, Finder finder) {
  return tester.widget<Text>(finder).data!;
}

void main() {
  group('BenchmarkDetailScreen sections and segment data', () {
    testWidgets('renders all five detailed sections for the default segment',
        (WidgetTester tester) async {
      final SalaryRange range = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );

      await tester.pumpWidget(
        _wrap(const BenchmarkDetailScreen()),
      );
      await tester.pumpAndSettle();

      // Standalone app bar and all five section cards.
      expect(find.text('Benchmark detail'), findsOneWidget);
      for (final Key key in <Key>[
        const Key('benchmark-detail-role-card'),
        const Key('benchmark-detail-range-card'),
        const Key('benchmark-detail-indicators-card'),
        const Key('benchmark-detail-experience-card'),
        const Key('benchmark-detail-insights-card'),
      ]) {
        expect(find.byKey(key), findsOneWidget);
      }
      for (final String heading in <String>[
        'Role information',
        'Salary range',
        'Comparison indicators',
        'Experience details',
        'Related insights',
      ]) {
        expect(find.text(heading), findsOneWidget);
      }

      // Role information.
      expect(
        _titleText(
            tester, find.byKey(const Key('benchmark-detail-role-title'))),
        sampleFlutterRole.title,
      );
      expect(
        find.byKey(const Key('benchmark-detail-role-description')),
        findsOneWidget,
      );
      expect(find.text(sampleFlutterRole.description), findsOneWidget);

      // Salary range values and position bar.
      expect(
        _titleText(
          tester,
          find.byKey(const Key('benchmark-detail-median-amount')),
        ),
        CurrencyFormatter.full(range.median, range.currency),
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-range-min')),
        CurrencyFormatter.full(range.min, range.currency),
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-range-median')),
        CurrencyFormatter.full(range.median, range.currency),
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-range-max')),
        CurrencyFormatter.full(range.max, range.currency),
      );
      expect(
        find.byKey(const Key('benchmark-detail-range-bar')),
        findsOneWidget,
      );
      expect(find.textContaining('${range.sampleSize} local sample records'),
          findsWidgets);

      // Comparison indicators.
      for (final MarketSalaryIndicator indicator
          in MarketSalaryIndicator.values) {
        expect(find.text(indicator.label), findsWidgets);
      }
      expect(
        find.byKey(const Key('benchmark-detail-indicator-market')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<AppCard>(
              find.byKey(const Key('benchmark-detail-indicator-market')),
            )
            .variant,
        AppCardVariant.accent,
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-pay-used')),
        CurrencyFormatter.full(range.median, range.currency),
      );

      // Experience details.
      expect(
        _rowValue(tester, const Key('benchmark-detail-experience')),
        sampleMidExperience.displayName,
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-company-size')),
        sampleLarge.displayName,
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-location')),
        sampleBengaluru.displayName,
      );

      // Related insights offline FX note.
      expect(find.text(MarketBenchmark.fxSummary), findsOneWidget);
    });

    testWidgets(
        'active comparison indicator follows initialPay above and below',
        (WidgetTester tester) async {
      final SalaryRange range = MarketBenchmark.rangeFor(
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );

      await tester.pumpWidget(
        _wrap(BenchmarkDetailScreen(initialPay: range.max * 1.2)),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<AppCard>(
              find.byKey(const Key('benchmark-detail-indicator-above')),
            )
            .variant,
        AppCardVariant.accent,
      );
      expect(
        tester
            .widget<AppCard>(
              find.byKey(const Key('benchmark-detail-indicator-market')),
            )
            .variant,
        AppCardVariant.outlined,
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-pay-used')),
        CurrencyFormatter.full(range.max * 1.2, range.currency),
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-vs-median')),
        contains('+'),
      );

      await tester.pumpWidget(
        _wrap(BenchmarkDetailScreen(initialPay: range.min * 0.5)),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<AppCard>(
              find.byKey(const Key('benchmark-detail-indicator-below')),
            )
            .variant,
        AppCardVariant.accent,
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-vs-median')),
        contains('-'),
      );
    });

    testWidgets('segment inputs update role, currency and experience details',
        (WidgetTester tester) async {
      final SalaryRange range = MarketBenchmark.rangeFor(
        role: sampleBackendRole,
        location: sampleLondon,
        experience: sampleSeniorExperience,
        companySize: sampleEnterprise,
      );

      await tester.pumpWidget(
        _wrap(const BenchmarkDetailScreen(
          initialRole: sampleBackendRole,
          initialLocation: sampleLondon,
          initialExperience: sampleSeniorExperience,
          initialCompanySize: sampleEnterprise,
        )),
      );
      await tester.pumpAndSettle();

      expect(
        _titleText(
            tester, find.byKey(const Key('benchmark-detail-role-title'))),
        sampleBackendRole.title,
      );
      expect(find.text(sampleBackendRole.description), findsOneWidget);
      expect(
        _titleText(
          tester,
          find.byKey(const Key('benchmark-detail-median-amount')),
        ),
        CurrencyFormatter.full(range.median, 'GBP'),
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-range-max')),
        CurrencyFormatter.full(range.max, 'GBP'),
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-experience')),
        sampleSeniorExperience.displayName,
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-company-size')),
        sampleEnterprise.displayName,
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-location')),
        sampleLondon.displayName,
      );
    });

    testWidgets('embedded renders only the scrollable body',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(const Scaffold(
          body: BenchmarkDetailScreen(embedded: true),
        )),
      );
      await tester.pumpAndSettle();

      expect(find.text('Benchmark detail'), findsNothing);
      expect(
        find.byKey(const Key('benchmark-detail-role-card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('benchmark-detail-insights-card')),
        findsOneWidget,
      );
    });
  });

  group('BenchmarkDetailScreen entry point', () {
    testWidgets('BenchmarkScreen detailed benchmark button pushes the screen',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const BenchmarkScreen()));
      await tester.pumpAndSettle();

      final Finder salaryField =
          find.byKey(const Key('benchmark-salary-field'));
      await _tapVisible(
        tester,
        find.descendant(of: salaryField, matching: find.byType(EditableText)),
      );
      await tester.enterText(
        find.descendant(of: salaryField, matching: find.byType(EditableText)),
        '1800000',
      );
      await tester.pumpAndSettle();

      await _tapVisible(
          tester, find.byKey(const Key('benchmark-detail-button')));
      expect(find.byType(BenchmarkDetailScreen), findsOneWidget);
      expect(
        _titleText(
            tester, find.byKey(const Key('benchmark-detail-role-title'))),
        sampleFlutterRole.title,
      );
      expect(
        _rowValue(tester, const Key('benchmark-detail-pay-used')),
        CurrencyFormatter.full(1800000, 'INR'),
      );
    });

    testWidgets('onOpenBenchmarkDetail override is invoked',
        (WidgetTester tester) async {
      bool opened = false;
      await tester.pumpWidget(
        _wrap(BenchmarkScreen(
          onOpenBenchmarkDetail: () => opened = true,
        )),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
          tester, find.byKey(const Key('benchmark-detail-button')));
      expect(opened, isTrue);
      expect(find.byType(BenchmarkDetailScreen), findsNothing);
    });
  });

  group('BenchmarkDetailScreen overflow and theming sweeps', () {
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
            _wrap(
              const BenchmarkDetailScreen(
                initialRole: sampleBackendRole,
                initialLocation: sampleLondon,
                initialExperience: sampleSeniorExperience,
                initialCompanySize: sampleEnterprise,
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}
