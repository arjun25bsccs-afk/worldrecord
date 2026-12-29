import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/main.dart';
import 'package:salary_scope/screens/onboarding/onboarding_page_data.dart';
import 'package:salary_scope/screens/login_screen.dart';
import 'package:salary_scope/screens/onboarding_screen.dart';
import 'package:salary_scope/screens/splash_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget home, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    darkTheme: AppTheme.dark,
    home: home,
  );
}

double? _currentPage(WidgetTester tester) {
  return tester.widget<PageView>(find.byType(PageView)).controller?.page;
}

/// Returns true if at least one matching widget's center lies inside the
/// horizontal screen bounds (ignores adjacent off-page items in PageView).
bool _onScreenHorizontally(WidgetTester tester, Finder finder) {
  final double screenWidth =
      tester.view.physicalSize.width / tester.view.devicePixelRatio;
  for (final Element element in finder.evaluate()) {
    final RenderObject? ro = element.renderObject;
    if (ro is RenderBox && ro.attached && ro.hasSize) {
      final double dx = ro.localToGlobal(Offset.zero).dx;
      final double centerX = dx + ro.size.width / 2;
      if (centerX >= 0 && centerX <= screenWidth) return true;
    }
  }
  return false;
}

void main() {
  group('OnboardingScreen content', () {
    test('defines the four required topics in order', () {
      expect(OnboardingPages.all, hasLength(4));
      expect(
          OnboardingPages.all.map((OnboardingPageData p) => p.visual),
          <OnboardingVisual>[
            OnboardingVisual.overview,
            OnboardingVisual.benchmark,
            OnboardingVisual.privacy,
            OnboardingVisual.features,
          ]);
    });

    testWidgets('page 1 introduces Salary Scope with Next, Skip and dots',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        OnboardingScreen(onFinished: () {}),
      ));
      await tester.pumpAndSettle();

      expect(find.text('WELCOME TO SALARY SCOPE'), findsWidgets);
      expect(
        _onScreenHorizontally(
          tester,
          find.text('Know your worth before you negotiate'),
        ),
        isTrue,
      );
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.byTooltip('Previous page'), findsNothing);
      expect(find.text('Get started'), findsNothing);
      expect(find.bySemanticsLabel('Page 1 of 4'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Next, Back and Get started walk through all four pages',
        (WidgetTester tester) async {
      int finishedCalls = 0;
      await tester.pumpWidget(_wrap(
        OnboardingScreen(onFinished: () => finishedCalls++),
      ));
      await tester.pumpAndSettle();

      const List<String> titles = <String>[
        'Know your worth before you negotiate',
        'Compare pay for the exact role you do',
        'Share pay data without sharing who you are',
        'One toolkit for smarter salary decisions',
      ];

      for (int i = 0; i < titles.length; i++) {
        expect(_currentPage(tester), closeTo(i, 0.001));
        expect(
          _onScreenHorizontally(tester, find.text(titles[i])),
          isTrue,
          reason: 'Expected page $i title "${titles[i]}" to be visible',
        );
        expect(find.bySemanticsLabel('Page ${i + 1} of 4'), findsOneWidget);

        if (i < titles.length - 1) {
          expect(find.text('Next'), findsOneWidget);
          expect(find.text('Skip'), findsOneWidget);
          await tester.tap(find.byKey(const Key('onboarding-next-button')));
          await tester.pumpAndSettle();
        } else {
          expect(find.text('Get started'), findsOneWidget);
          expect(find.text('Next'), findsNothing);
          expect(find.text('Skip'), findsNothing);
        }
      }

      // Page 4 features are all displayed.
      for (final String feature in <String>[
        'Benchmark explorer',
        'Offer comparison',
        'Negotiation insights',
        'Saved benchmarks',
      ]) {
        expect(find.text(feature), findsOneWidget);
      }

      // Navigate back once with top-bar back arrow, then return and finish.
      await tester.tap(find.byTooltip('Previous page'));
      await tester.pumpAndSettle();
      expect(_currentPage(tester), closeTo(2, 0.001));
      expect(
        _onScreenHorizontally(
          tester,
          find.text('Share pay data without sharing who you are'),
        ),
        isTrue,
      );

      // Reaching the last page via indicator or Next.
      await tester.tap(find.bySemanticsLabel('Go to page 4'));
      await tester.pumpAndSettle();
      expect(_currentPage(tester), closeTo(3, 0.001));

      await tester.tap(find.byKey(const Key('onboarding-get-started-button')));
      expect(finishedCalls, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('benchmark and privacy pages show their explanation points',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        OnboardingScreen(initialPage: 1, onFinished: () {}),
      ));
      await tester.pumpAndSettle();

      expect(
        _onScreenHorizontally(
          tester,
          find.text('Percentile ranges (P25, P50, P75)'),
        ),
        isTrue,
      );
      expect(find.text('Median (P50)'), findsWidgets);

      await tester.tap(find.byKey(const Key('onboarding-next-button')));
      await tester.pumpAndSettle();

      expect(
        _onScreenHorizontally(
          tester,
          find.text('No personal identity collected'),
        ),
        isTrue,
      );
      expect(find.text('Never shared'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Skip invokes onFinished from any non-last page',
        (WidgetTester tester) async {
      int finishedCalls = 0;
      await tester.pumpWidget(_wrap(
        OnboardingScreen(onFinished: () => finishedCalls++),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('onboarding-skip-button')));
      expect(finishedCalls, 1);
    });

    testWidgets('horizontal swipes navigate forward and back',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        OnboardingScreen(onFinished: () {}),
      ));
      await tester.pumpAndSettle();

      await tester.fling(find.byType(PageView), const Offset(-350, 0), 1200);
      await tester.pumpAndSettle();
      expect(_currentPage(tester), closeTo(1, 0.001));

      await tester.fling(find.byType(PageView), const Offset(350, 0), 1200);
      await tester.pumpAndSettle();
      expect(_currentPage(tester), closeTo(0, 0.001));
    });

    testWidgets('renders cleanly in dark theme without overflow',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        OnboardingScreen(onFinished: () {}),
        theme: AppTheme.dark,
      ));
      await tester.pumpAndSettle();

      for (int i = 0; i < 4; i++) {
        expect(tester.takeException(), isNull);
        if (i < 3) {
          await tester.tap(find.byKey(const Key('onboarding-next-button')));
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets('no vertical overflow on small portrait or landscape phones',
        (WidgetTester tester) async {
      addTearDown(tester.view.reset);

      for (final Size size in <Size>[
        const Size(360, 640),
        const Size(640, 360),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(_wrap(
          OnboardingScreen(
            key: ValueKey<String>('onboarding-${size.width}x${size.height}'),
            onFinished: () {},
          ),
        ));
        await tester.pumpAndSettle();

        for (int i = 0; i < 4; i++) {
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow at size $size on onboarding page $i',
          );
          if (i < 3) {
            await tester.tap(find.byKey(const Key('onboarding-next-button')));
            await tester.pumpAndSettle();
          }
        }
      }
    });
  });

  testWidgets('SalaryScopeApp flows Splash -> Onboarding -> Login',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const SalaryScopeApp(splashDuration: Duration(milliseconds: 200)),
    );
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding-skip-button')));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
