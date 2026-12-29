import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/main.dart';
import 'package:salary_scope/screens/login_screen.dart';
import 'package:salary_scope/screens/onboarding_screen.dart';
import 'package:salary_scope/screens/splash_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget home, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    home: home,
  );
}

EditableText _passwordEditable(WidgetTester tester) {
  return tester.widget<EditableText>(
    find.descendant(
      of: find.byKey(const Key('login-password-field')),
      matching: find.byType(EditableText),
    ),
  );
}

EditableText _emailEditable(WidgetTester tester) {
  return tester.widget<EditableText>(
    find.descendant(
      of: find.byKey(const Key('login-email-field')),
      matching: find.byType(EditableText),
    ),
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

void main() {
  group('LoginScreen validators', () {
    test('validateEmail accepts valid emails and rejects invalid ones', () {
      expect(LoginScreen.validateEmail(null), isNotNull);
      expect(LoginScreen.validateEmail('   '), isNotNull);
      expect(LoginScreen.validateEmail('not-an-email'), isNotNull);
      expect(LoginScreen.validateEmail('user@'), isNotNull);
      expect(LoginScreen.validateEmail('@domain.com'), isNotNull);
      expect(LoginScreen.validateEmail('user@domain'), isNotNull);
      expect(LoginScreen.validateEmail('user name@domain.com'), isNotNull);

      expect(LoginScreen.validateEmail('demo@salaryscope.app'), isNull);
      expect(
          LoginScreen.validateEmail(' user.name+tag@company.co.in '), isNull);
    });

    test('validatePassword enforces required and minimum length', () {
      expect(LoginScreen.validatePassword(null), 'Enter your password');
      expect(LoginScreen.validatePassword(''), 'Enter your password');
      expect(
        LoginScreen.validatePassword('12345'),
        'Password must be at least 6 characters',
      );
      expect(LoginScreen.validatePassword('123456'), isNull);
      expect(LoginScreen.validatePassword(LoginScreen.demoPassword), isNull);
    });
  });

  group('LoginScreen form and password visibility', () {
    testWidgets('renders email, password and actions with password obscured',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        LoginScreen(authDelay: Duration.zero, onSignedIn: (_) {}),
      ));
      await tester.pump();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Email address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.byKey(const Key('login-submit-button')), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.text('Use demo account'), findsOneWidget);
      expect(_passwordEditable(tester).obscureText, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('password visibility toggle shows and hides password text',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        LoginScreen(authDelay: Duration.zero, onSignedIn: (_) {}),
      ));
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('login-password-field')),
        'secret12',
      );
      await tester.pump();

      expect(_passwordEditable(tester).obscureText, isTrue);
      expect(find.byTooltip('Show text'), findsOneWidget);

      await tester.tap(find.byTooltip('Show text'));
      await tester.pump();
      expect(_passwordEditable(tester).obscureText, isFalse);
      expect(find.byTooltip('Hide text'), findsOneWidget);

      await tester.tap(find.byTooltip('Hide text'));
      await tester.pump();
      expect(_passwordEditable(tester).obscureText, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'empty and invalid inputs show validation errors and do not sign in',
        (WidgetTester tester) async {
      final List<String> signedInEmails = <String>[];

      await tester.pumpWidget(_wrap(
        LoginScreen(
          authDelay: const Duration(milliseconds: 100),
          onSignedIn: signedInEmails.add,
        ),
      ));
      await tester.pump();

      // Empty form submit.
      await _tapVisible(
        tester,
        find.byKey(const Key('login-submit-button')),
      );
      expect(find.text('Enter your email address'), findsOneWidget);
      expect(find.text('Enter your password'), findsOneWidget);

      // Invalid email + short password.
      await tester.enterText(
        find.byKey(const Key('login-email-field')),
        'bad-email',
      );
      await tester.enterText(
        find.byKey(const Key('login-password-field')),
        '123',
      );
      await tester.pump();

      await _tapVisible(
        tester,
        find.byKey(const Key('login-submit-button')),
      );
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(
        find.text('Password must be at least 6 characters'),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(signedInEmails, isEmpty);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Use demo account fills credentials and clears errors',
        (WidgetTester tester) async {
      final List<String> signedInEmails = <String>[];

      await tester.pumpWidget(_wrap(
        LoginScreen(
          authDelay: const Duration(milliseconds: 100),
          onSignedIn: signedInEmails.add,
        ),
      ));
      await tester.pump();

      // Trigger errors first.
      await _tapVisible(
        tester,
        find.byKey(const Key('login-submit-button')),
      );
      expect(find.text('Enter your email address'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const Key('login-fill-demo-button')),
      );
      await tester.pump();

      expect(_emailEditable(tester).controller.text, LoginScreen.demoEmail);
      expect(
        _passwordEditable(tester).controller.text,
        LoginScreen.demoPassword,
      );
      expect(find.text('Enter your email address'), findsNothing);
      expect(find.text('Enter your password'), findsNothing);

      await _tapVisible(
        tester,
        find.byKey(const Key('login-submit-button')),
      );
      expect(find.text('Signing in...'), findsOneWidget);

      // Double-tap during simulated sign-in must not fire twice.
      await _tapVisible(
        tester,
        find.byKey(const Key('login-submit-button')),
      );

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(signedInEmails, <String>[LoginScreen.demoEmail]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('trims email on sign-in and submits from keyboard Done action',
        (WidgetTester tester) async {
      final List<String> signedInEmails = <String>[];

      await tester.pumpWidget(_wrap(
        LoginScreen(
          authDelay: const Duration(milliseconds: 100),
          onSignedIn: signedInEmails.add,
        ),
      ));
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('login-email-field')),
        '  anita.rao@example.com  ',
      );
      await tester.enterText(
        find.byKey(const Key('login-password-field')),
        'myPass9',
      );
      await tester.pump();

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(signedInEmails, <String>['anita.rao@example.com']);
    });
  });

  group('LoginScreen navigation', () {
    testWidgets('pops pushed route when Back is tapped',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => LoginScreen(onSignedIn: (_) {}),
                    ),
                  ),
                  child: const Text('Open login'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open login'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Open login'), findsOneWidget);
    });

    testWidgets('calls custom onBack and onForgotPassword callbacks',
        (WidgetTester tester) async {
      int backCalls = 0;
      int forgotCalls = 0;

      await tester.pumpWidget(_wrap(
        LoginScreen(
          onBack: () => backCalls++,
          onForgotPassword: () => forgotCalls++,
          onSignedIn: (_) {},
        ),
      ));
      await tester.pump();

      await tester.tap(find.byTooltip('Back'));
      await tester.pump();
      expect(backCalls, 1);

      await _tapVisible(
        tester,
        find.byKey(const Key('login-forgot-password-button')),
      );
      expect(forgotCalls, 1);
    });

    testWidgets('Forgot password without handler shows helpful demo snackbar',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        LoginScreen(onSignedIn: (_) {}),
      ));
      await tester.pump();

      await _tapVisible(
        tester,
        find.byKey(const Key('login-forgot-password-button')),
      );
      await tester.pump(const Duration(milliseconds: 350));

      expect(
        find.text(
          'Demo mode: use the demo account or any password with 6+ characters.',
        ),
        findsOneWidget,
      );

      // Let snackbar timer finish cleanly.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('nextScreenBuilder replaces login route on successful sign-in',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        LoginScreen(
          authDelay: const Duration(milliseconds: 100),
          nextScreenBuilder: (_) => const Scaffold(
            body: Center(child: Text('Destination dashboard')),
          ),
        ),
      ));
      await tester.pump();

      await _tapVisible(
        tester,
        find.byKey(const Key('login-fill-demo-button')),
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('login-submit-button')),
      );

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Destination dashboard'), findsOneWidget);

      // Login was replaced, so popping must not return to the login form.
      final NavigatorState navigator =
          tester.state<NavigatorState>(find.byType(Navigator).first);
      expect(navigator.canPop(), isFalse);
      expect(tester.takeException(), isNull);
    });
  });

  group('LoginScreen responsiveness and themes', () {
    testWidgets(
        'renders without overflow across compact, landscape and wide sizes',
        (WidgetTester tester) async {
      addTearDown(tester.view.reset);

      const List<Size> sizes = <Size>[
        Size(320, 568),
        Size(360, 640),
        Size(640, 360),
        Size(900, 420),
        Size(1280, 800),
      ];

      for (final Size size in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(_wrap(
          LoginScreen(
            key: ValueKey<String>('login-${size.width}x${size.height}'),
            onBack: () {},
            onSignedIn: (_) {},
          ),
        ));
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'LoginScreen overflowed at size $size',
        );
        expect(find.text('Welcome back'), findsOneWidget);
        expect(find.text('Email address'), findsOneWidget);

        const String heroHeadline = 'Benchmark smarter.\nNegotiate stronger.';
        if (size.width >= 840) {
          expect(find.text(heroHeadline), findsOneWidget);
        } else {
          expect(find.text(heroHeadline), findsNothing);
        }
      }
    });

    testWidgets('renders cleanly in dark theme without overflow',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        LoginScreen(onBack: () {}, onSignedIn: (_) {}),
        theme: AppTheme.dark,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      final Text title = tester.widget<Text>(find.text('Welcome back'));
      expect(title.style?.color, AppColors.white);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('SalaryScopeApp flows Splash -> Onboarding -> Login -> Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SalaryScopeApp(
        splashDuration: const Duration(milliseconds: 100),
        postLoginBuilder: (_) => const Scaffold(
          body: Center(child: Text('Home dashboard')),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);

    // Finish onboarding -> pushed to Login.
    await tester.tap(find.byKey(const Key('onboarding-skip-button')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    // Back from Login returns to Onboarding.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);

    // Complete onboarding again and sign in with demo credentials.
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

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('Home dashboard'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
