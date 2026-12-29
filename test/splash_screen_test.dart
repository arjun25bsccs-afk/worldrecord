import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/main.dart';
import 'package:salary_scope/screens/splash_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget home) {
  return MaterialApp(
    theme: AppTheme.light,
    home: home,
  );
}

void main() {
  group('SplashScreen branding', () {
    testWidgets('renders brand mark, name, tagline and progress indicator',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        SplashScreen(
          nextScreenBuilder: (_) => const Scaffold(body: Text('Next')),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 1000));

      expect(find.byType(AppLogoMark), findsOneWidget);
      expect(find.text('Salary Scope'), findsOneWidget);
      expect(
        find.text('Know your worth. Negotiate with confidence.'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Loading Salary Scope'), findsOneWidget);

      // Brand title color is white on navy background.
      final Text title = tester.widget<Text>(find.text('Salary Scope'));
      expect(title.style?.color, AppColors.white);

      // Custom navy + teal background scaffold.
      final Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppColors.navyDark);

      // Unmount cleanly to cancel splash timer.
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });

    testWidgets('disposal before duration cancels timer cleanly',
        (WidgetTester tester) async {
      int finishedCalls = 0;
      await tester.pumpWidget(_wrap(
        SplashScreen(
          duration: const Duration(seconds: 30),
          onFinished: () => finishedCalls++,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 31));

      expect(finishedCalls, 0);
      expect(tester.takeException(), isNull);
    });
  });

  group('SplashScreen transitions', () {
    testWidgets('cross-fades and replaces route with nextScreenBuilder',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        SplashScreen(
          duration: const Duration(milliseconds: 300),
          transitionDuration: const Duration(milliseconds: 200),
          nextScreenBuilder: (_) => const Scaffold(
            key: ValueKey<String>('onboarding-destination'),
            body: Center(child: Text('Onboarding screen')),
          ),
        ),
      ));

      expect(find.text('Onboarding screen'), findsNothing);
      expect(find.byType(SplashScreen), findsOneWidget);

      // Before minimum duration elapses, still on splash.
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('onboarding-destination')),
        findsOneWidget,
      );
      expect(find.text('Onboarding screen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'onFinished supports dynamic onboarding vs login choice and '
        'takes precedence over nextScreenBuilder', (WidgetTester tester) async {
      int finishedCalls = 0;
      int builderCalls = 0;
      bool firstLaunch = true;

      Widget destinationFor(bool isFirstLaunch) {
        return isFirstLaunch ? const Text('Onboarding') : const Text('Login');
      }

      // Simulate a stateful AuthGate swapping onboarding/login after splash.
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SplashScreen(
                duration: Duration.zero,
                nextScreenBuilder: (_) {
                  builderCalls++;
                  return const Text('Fixed destination');
                },
                onFinished: () {
                  finishedCalls++;
                  setState(() => firstLaunch = !firstLaunch);
                },
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(finishedCalls, 1);
      expect(builderCalls, 0);
      expect(firstLaunch, isFalse);
      expect(destinationFor(firstLaunch), isNotNull);
    });

    testWidgets('waits for async initialize before completing',
        (WidgetTester tester) async {
      final Completer<void> initCompleter = Completer<void>();
      int finishedCalls = 0;

      await tester.pumpWidget(_wrap(
        SplashScreen(
          duration: const Duration(milliseconds: 100),
          initialize: () => initCompleter.future,
          onFinished: () => finishedCalls++,
        ),
      ));

      // Minimum display elapsed, but local storage init not finished yet.
      await tester.pump(const Duration(milliseconds: 250));
      expect(finishedCalls, 0);
      expect(find.byType(SplashScreen), findsOneWidget);

      initCompleter.complete();
      await tester.pump();
      await tester.pump();
      expect(finishedCalls, 1);
    });

    testWidgets('non-fatal initialize errors do not strand the splash',
        (WidgetTester tester) async {
      int finishedCalls = 0;

      await tester.pumpWidget(_wrap(
        SplashScreen(
          duration: const Duration(milliseconds: 100),
          initialize: () async => throw StateError('local store unavailable'),
          onFinished: () => finishedCalls++,
        ),
      ));

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(finishedCalls, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('AppLogo', () {
    testWidgets('renders vertical, horizontal and mark-only variants cleanly',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        ColoredBox(
          color: AppColors.navy,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const <Widget>[
              AppLogo(tagline: 'Salary intelligence'),
              SizedBox(height: 24),
              AppLogo.horizontal(onDark: true),
              SizedBox(height: 24),
              AppLogo(markSize: 40, showName: false),
            ],
          ),
        ),
      ));

      expect(find.text('Salary Scope'), findsNWidgets(2));
      expect(find.text('Salary intelligence'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('SalaryScopeApp transitions to injected postSplashBuilder',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SalaryScopeApp(
        splashDuration: const Duration(milliseconds: 200),
        postSplashBuilder: (_) => const Scaffold(
          body: Center(child: Text('Custom login destination')),
        ),
      ),
    );
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Custom login destination'), findsOneWidget);
  });
}
