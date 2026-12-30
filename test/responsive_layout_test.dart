import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/screens/anonymous_salary_submission_screen.dart';
import 'package:salary_scope/screens/benchmark_detail_screen.dart';
import 'package:salary_scope/screens/dashboard_screen.dart';
import 'package:salary_scope/screens/forgot_password_screen.dart';
import 'package:salary_scope/screens/login_screen.dart';
import 'package:salary_scope/screens/main_navigation_screen.dart';
import 'package:salary_scope/screens/negotiation_tips_screen.dart';
import 'package:salary_scope/screens/onboarding_screen.dart';
import 'package:salary_scope/screens/profile_detail_screen.dart';
import 'package:salary_scope/screens/register_screen.dart';
import 'package:salary_scope/screens/salary_comparison_screen.dart';
import 'package:salary_scope/screens/salary_distribution_screen.dart';
import 'package:salary_scope/screens/settings_screen.dart';
import 'package:salary_scope/screens/splash_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/widgets/app_bottom_nav.dart';
import 'package:salary_scope/widgets/app_top_bar.dart';

void _noop() {}

Widget _wrap(
  Widget child, {
  ThemeData? theme,
  double textScale = 1.0,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? AppTheme.light,
    builder: (BuildContext context, Widget? appChild) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: appChild!,
      );
    },
    home: child,
  );
}

void _setViewport(
  WidgetTester tester,
  Size size, {
  double keyboardBottom = 0,
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.view.viewInsets = keyboardBottom > 0
      ? FakeViewPadding(bottom: keyboardBottom)
      : FakeViewPadding.zero;
}

Future<void> _pumpFrames(WidgetTester tester, [int frames = 8]) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _exerciseVerticalScroll(WidgetTester tester) async {
  final List<ScrollableState> states = tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .where(
        (ScrollableState s) =>
            s.widget.axisDirection == AxisDirection.down &&
            s.position.hasContentDimensions &&
            s.position.maxScrollExtent > 0,
      )
      .toList();
  for (final ScrollableState s in states) {
    if (s.mounted) s.position.jumpTo(s.position.maxScrollExtent);
  }
  await _pumpFrames(tester, 3);
  for (final ScrollableState s in states) {
    if (s.mounted) s.position.jumpTo(0);
  }
  await _pumpFrames(tester, 3);
}

Finder _editableIn(Key fieldKey) {
  return find.descendant(
    of: find.byKey(fieldKey),
    matching: find.byType(EditableText),
  );
}

void main() {
  group('Narrow phones and high text scale', () {
    testWidgets(
      'core screens render and scroll without overflow at 280px and 1.3x scale',
      (WidgetTester tester) async {
        addTearDown(tester.view.reset);
        _setViewport(tester, const Size(280, 653));

        final Map<String, Widget Function()> builders =
            <String, Widget Function()>{
          'splash': () => const SplashScreen(duration: Duration(days: 1)),
          'onboarding-0': () => const OnboardingScreen(
                initialPage: 0,
                onFinished: _noop,
              ),
          'onboarding-1': () => const OnboardingScreen(
                initialPage: 1,
                onFinished: _noop,
              ),
          'onboarding-2': () => const OnboardingScreen(
                initialPage: 2,
                onFinished: _noop,
              ),
          'onboarding-3': () => const OnboardingScreen(
                initialPage: 3,
                onFinished: _noop,
              ),
          'login': () => const LoginScreen(),
          'register': () => const RegisterScreen(),
          'forgot-password': () => const ForgotPasswordScreen(),
          'shell-home': () => const MainNavigationScreen(initialIndex: 0),
          'shell-benchmark': () => const MainNavigationScreen(initialIndex: 1),
          'shell-compare': () => const MainNavigationScreen(initialIndex: 2),
          'shell-trends': () => const MainNavigationScreen(initialIndex: 3),
          'shell-profile': () => const MainNavigationScreen(initialIndex: 4),
          'anonymous-submission': () => const AnonymousSalarySubmissionScreen(),
          'salary-comparison': () => const SalaryComparisonScreen(),
          'salary-distribution': () => const SalaryDistributionScreen(),
          'negotiation-tips': () => const NegotiationTipsScreen(),
          'settings': () => const SettingsScreen(),
          'profile-detail': () => const ProfileDetailScreen(),
          'benchmark-detail': () => const BenchmarkDetailScreen(),
        };

        for (final MapEntry<String, Widget Function()> entry
            in builders.entries) {
          await tester.pumpWidget(_wrap(entry.value(), textScale: 1.3));
          await _pumpFrames(tester);
          expect(
            tester.takeException(),
            isNull,
            reason: '${entry.key} initial layout',
          );
          await _exerciseVerticalScroll(tester);
          expect(
            tester.takeException(),
            isNull,
            reason: '${entry.key} scrolled layout',
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(milliseconds: 50));
        }
      },
    );

    testWidgets(
      'dense charts and cards survive 1.6x text scale on 280px and 320px phones',
      (WidgetTester tester) async {
        addTearDown(tester.view.reset);
        for (final Size size in <Size>[
          const Size(280, 653),
          const Size(320, 568),
        ]) {
          _setViewport(tester, size);
          for (final (String, Widget) case_ in <(String, Widget)>[
            (
              'shell-home',
              const MainNavigationScreen(
                key: ValueKey<String>('home-1.6'),
                initialIndex: 0,
              ),
            ),
            (
              'shell-benchmark',
              const MainNavigationScreen(
                key: ValueKey<String>('bench-1.6'),
                initialIndex: 1,
              ),
            ),
            (
              'shell-trends',
              const MainNavigationScreen(
                key: ValueKey<String>('trends-1.6'),
                initialIndex: 3,
              ),
            ),
            (
              'salary-distribution',
              const SalaryDistributionScreen(),
            ),
            ('negotiation-tips', const NegotiationTipsScreen()),
            (
              'onboarding-benchmark',
              const OnboardingScreen(initialPage: 1, onFinished: _noop),
            ),
          ]) {
            await tester.pumpWidget(
              _wrap(case_.$2, textScale: 1.6, theme: AppTheme.dark),
            );
            await _pumpFrames(tester);
            expect(
              tester.takeException(),
              isNull,
              reason: '${case_.$1} at $size (dark, 1.6x)',
            );
            await _exerciseVerticalScroll(tester);
            expect(
              tester.takeException(),
              isNull,
              reason: '${case_.$1} scrolled at $size (dark, 1.6x)',
            );
          }
          await tester.pumpWidget(const SizedBox.shrink());
        }
      },
    );
  });

  group('Short landscape keyboard handling', () {
    testWidgets(
      'shell hides bottom nav and app bar only while keyboard is open in short landscape',
      (WidgetTester tester) async {
        addTearDown(tester.view.reset);
        for (final Size size in <Size>[
          const Size(640, 360),
          const Size(568, 320),
        ]) {
          _setViewport(tester, size, keyboardBottom: 260);
          await tester.pumpWidget(
            _wrap(const MainNavigationScreen(initialIndex: 2)),
          );
          await _pumpFrames(tester);

          expect(find.byType(IndexedStack), findsWidgets);
          expect(find.byType(AppBottomNav), findsNothing);
          expect(find.byType(AppTopBar), findsNothing);
          expect(tester.takeException(), isNull);

          final Finder baseField = _editableIn(const Key('compare-a-base'));
          await tester.ensureVisible(baseField);
          await _pumpFrames(tester, 3);
          await tester.enterText(baseField, '1850000');
          await _pumpFrames(tester, 2);
          expect(tester.takeException(), isNull);

          tester.view.viewInsets = FakeViewPadding.zero;
          await _pumpFrames(tester, 2);
          expect(find.byType(AppBottomNav), findsOneWidget);
          expect(find.byType(AppTopBar), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'auth layout collapses top bar for keyboard in short landscape and restores it',
      (WidgetTester tester) async {
        addTearDown(tester.view.reset);
        _setViewport(tester, const Size(568, 320), keyboardBottom: 260);
        await tester.pumpWidget(_wrap(const LoginScreen()));
        await _pumpFrames(tester);

        expect(find.byType(AppTopBar), findsNothing);
        expect(tester.takeException(), isNull);

        final Finder emailField = _editableIn(const Key('login-email-field'));
        await tester.ensureVisible(emailField);
        await _pumpFrames(tester, 2);
        await tester.tap(emailField);
        await _pumpFrames(tester, 2);
        expect(tester.testTextInput.isVisible, isTrue);
        await tester.enterText(emailField, 'arjun@example.com');
        expect(tester.takeException(), isNull);

        tester.view.viewInsets = FakeViewPadding.zero;
        await _pumpFrames(tester, 2);
        expect(find.byType(AppTopBar), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'anonymous submission advances focus from salary to bonus with keyboard next',
      (WidgetTester tester) async {
        addTearDown(tester.view.reset);
        _setViewport(tester, const Size(640, 360), keyboardBottom: 260);
        await tester.pumpWidget(_wrap(const AnonymousSalarySubmissionScreen()));
        await _pumpFrames(tester);

        expect(find.byType(AppBottomNav), findsNothing);
        expect(tester.takeException(), isNull);

        final Finder salaryField =
            _editableIn(const Key('anon-sub-salary-field'));

        await tester.ensureVisible(salaryField);
        await _pumpFrames(tester, 2);
        await tester.tap(salaryField);
        await _pumpFrames(tester, 2);
        await tester.enterText(salaryField, '2200000');
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await _pumpFrames(tester, 2);

        final EditableText salaryEditable =
            tester.widget<EditableText>(salaryField);
        final EditableText bonusEditable = tester.widget<EditableText>(
          find
              .descendant(
                of: find.byKey(const Key('anon-sub-bonus-field')),
                matching: find.byType(EditableText),
              )
              .first,
        );
        expect(salaryEditable.focusNode.hasFocus, isFalse);
        expect(bonusEditable.focusNode.hasFocus, isTrue);
        expect(tester.takeException(), isNull);

        tester.view.viewInsets = FakeViewPadding.zero;
        await _pumpFrames(tester, 2);
        expect(find.byType(AppTopBar), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'onboarding and splash never overflow in short landscape with keyboard inset',
      (WidgetTester tester) async {
        addTearDown(tester.view.reset);
        for (final Size size in <Size>[
          const Size(568, 320),
          const Size(640, 360),
        ]) {
          _setViewport(tester, size, keyboardBottom: 260);

          for (int page = 0; page < 4; page++) {
            await tester.pumpWidget(
              _wrap(OnboardingScreen(initialPage: page, onFinished: _noop)),
            );
            await _pumpFrames(tester);
            expect(tester.takeException(), isNull, reason: 'onboarding $page');
          }

          await tester.pumpWidget(
            _wrap(const SplashScreen(duration: Duration(days: 1))),
          );
          await _pumpFrames(tester, 4);
          expect(tester.takeException(), isNull, reason: 'splash');
          await tester.pumpWidget(const SizedBox.shrink());
        }
      },
    );

    testWidgets(
      'dashboard modal sheets handle keyboard inset on short landscape',
      (WidgetTester tester) async {
        addTearDown(tester.view.reset);
        _setViewport(tester, const Size(640, 360));
        await tester.pumpWidget(_wrap(const DashboardScreen()));
        await _pumpFrames(tester);

        for (final Key triggerKey in <Key>[
          const Key('dashboard-activity-item-entry-001'),
          const Key('dashboard-shortcut-saved'),
          const Key('dashboard-shortcut-tips'),
        ]) {
          final Finder trigger = find.byKey(triggerKey);
          await tester.ensureVisible(trigger);
          await _pumpFrames(tester, 2);
          await tester.tap(trigger);
          await _pumpFrames(tester, 4);

          tester.view.viewInsets = FakeViewPadding(bottom: 260);
          await _pumpFrames(tester, 3);
          expect(tester.takeException(), isNull,
              reason: 'sheet $triggerKey kb');

          if (triggerKey == const Key('dashboard-shortcut-tips')) {
            expect(find.byType(SelectableText), findsNWidgets(3));
          }

          tester.view.viewInsets = FakeViewPadding.zero;
          await tester.tapAt(const Offset(4, 4));
          await _pumpFrames(tester, 4);
          expect(tester.takeException(), isNull, reason: 'dismiss $triggerKey');
        }
      },
    );
  });
}
