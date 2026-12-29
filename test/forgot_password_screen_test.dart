import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/main.dart';
import 'package:salary_scope/screens/forgot_password_screen.dart';
import 'package:salary_scope/screens/login_screen.dart';
import 'package:salary_scope/screens/onboarding_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/auth_validators.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget home, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    home: home,
  );
}

EditableText _emailEditable(WidgetTester tester) {
  return tester.widget<EditableText>(
    find.descendant(
      of: find.byKey(const Key('forgot-email-field')),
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

Future<void> _enterEmail(WidgetTester tester, String text) async {
  final Finder field = find.byKey(const Key('forgot-email-field'));
  await tester.ensureVisible(field);
  await tester.pump();
  await tester.enterText(field, text);
  await tester.pump();
}

Future<void> _submitAndFinish(
  WidgetTester tester, {
  Duration authDelay = const Duration(milliseconds: 120),
}) async {
  await _tapVisible(
    tester,
    find.byKey(const Key('forgot-submit-button')),
  );
  // Advance past the simulated delay without pumpAndSettle while the
  // button's loading spinner is still active.
  await tester.pump(authDelay + const Duration(milliseconds: 50));
  await tester.pumpAndSettle();
}

void main() {
  group('ForgotPasswordScreen email validation', () {
    test('validateEmail shares AuthValidators.email rules', () {
      expect(ForgotPasswordScreen.validateEmail(null), isNotNull);
      expect(ForgotPasswordScreen.validateEmail('   '), isNotNull);
      expect(ForgotPasswordScreen.validateEmail('invalid'), isNotNull);
      expect(ForgotPasswordScreen.validateEmail('a@b'), isNotNull);
      expect(
        ForgotPasswordScreen.validateEmail('bad'),
        AuthValidators.email('bad'),
      );
      expect(
        ForgotPasswordScreen.validateEmail('  person@example.com  '),
        isNull,
      );
    });

    testWidgets('renders form fields and demo notice with no confirmation yet',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        const ForgotPasswordScreen(),
      ));
      await tester.pump();

      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.text('Email address'), findsOneWidget);
      expect(find.byKey(const Key('forgot-email-field')), findsOneWidget);
      expect(find.byKey(const Key('forgot-submit-button')), findsOneWidget);
      expect(find.text('Get reset link'), findsOneWidget);
      expect(find.text('Use demo email'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.textContaining('no email is sent'), findsOneWidget);
      expect(
        find.text('Reset link ready (demo)'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('blocks empty and invalid emails without showing confirmation',
        (WidgetTester tester) async {
      final List<String> requested = <String>[];

      await tester.pumpWidget(_wrap(
        ForgotPasswordScreen(
          authDelay: const Duration(milliseconds: 100),
          onResetRequested: requested.add,
        ),
      ));
      await tester.pump();

      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-submit-button')),
      );
      expect(find.text('Enter your email address'), findsOneWidget);

      await _enterEmail(tester, 'not-an-email');
      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-submit-button')),
      );
      expect(find.text('Enter a valid email address'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(requested, isEmpty);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.text('Reset link ready (demo)'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('ForgotPasswordScreen confirmation flow', () {
    testWidgets('Use demo email prefills address and clears prior error',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const ForgotPasswordScreen()));
      await tester.pump();

      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-submit-button')),
      );
      expect(find.text('Enter your email address'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-use-demo-email-button')),
      );

      expect(
        _emailEditable(tester).controller.text,
        ForgotPasswordScreen.demoEmail,
      );
      expect(find.text('Enter your email address'), findsNothing);
    });

    testWidgets(
        'valid submit shows loading then frontend-only confirmation '
        'with trimmed email and calls hook once', (WidgetTester tester) async {
      final List<String> requested = <String>[];

      await tester.pumpWidget(_wrap(
        ForgotPasswordScreen(
          authDelay: const Duration(milliseconds: 200),
          onResetRequested: requested.add,
        ),
      ));
      await tester.pump();

      await _enterEmail(tester, '  anita@example.com  ');
      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-submit-button')),
      );

      // Loading state is visible during authDelay and blocks double submits.
      expect(find.text('Please wait'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-submit-button')),
      );

      await tester.pump(const Duration(milliseconds: 260));
      await tester.pumpAndSettle();

      expect(requested, <String>['anita@example.com']);
      expect(find.text('Forgot password?'), findsNothing);
      expect(find.byKey(const Key('forgot-email-field')), findsNothing);
      expect(find.text('Reset link ready (demo)'), findsOneWidget);
      expect(
        find.textContaining('no email was sent'),
        findsOneWidget,
      );

      final SelectableText emailText = tester.widget<SelectableText>(
        find.byKey(const Key('forgot-confirmation-email')),
      );
      expect(emailText.data, 'anita@example.com');
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'works without onResetRequested and supports Edit email plus '
        'keyboard Done resubmit', (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        const ForgotPasswordScreen(
          initialEmail: 'initial@example.com',
          authDelay: Duration(milliseconds: 80),
        ),
      ));
      await tester.pump();

      // Focus field via typing so the input connection receives Done.
      await _enterEmail(tester, 'initial@example.com');

      // Submit via keyboard Done action.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pumpAndSettle();

      expect(find.text('Reset link ready (demo)'), findsOneWidget);
      expect(
        tester
            .widget<SelectableText>(
              find.byKey(const Key('forgot-confirmation-email')),
            )
            .data,
        'initial@example.com',
      );

      // Return to form and confirm previous email is preserved.
      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-edit-email-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Forgot password?'), findsOneWidget);
      expect(
        _emailEditable(tester).controller.text,
        'initial@example.com',
      );

      await _enterEmail(tester, 'second@example.com');
      await _submitAndFinish(
        tester,
        authDelay: const Duration(milliseconds: 80),
      );

      expect(
        tester
            .widget<SelectableText>(
              find.byKey(const Key('forgot-confirmation-email')),
            )
            .data,
        'second@example.com',
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('ForgotPasswordScreen navigation', () {
    testWidgets(
        'custom onBack, onSignIn footer and confirmation Back to '
        'sign in callbacks fire', (WidgetTester tester) async {
      int backCalls = 0;
      final List<String> signInCalls = <String>[];

      await tester.pumpWidget(_wrap(
        ForgotPasswordScreen(
          authDelay: Duration.zero,
          onBack: () => backCalls++,
          onSignIn: () => signInCalls.add('sign-in'),
        ),
      ));
      await tester.pump();

      await tester.tap(find.byTooltip('Back'));
      await tester.pump();
      expect(backCalls, 1);

      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-sign-in-link-button')),
      );
      expect(signInCalls, <String>['sign-in']);

      await _enterEmail(tester, 'user@example.com');
      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-submit-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reset link ready (demo)'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-back-to-sign-in-button')),
      );
      expect(signInCalls, <String>['sign-in', 'sign-in']);
    });

    testWidgets(
        'default Back and confirmation Back to sign in pop pushed route',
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
                      builder: (_) => const ForgotPasswordScreen(
                        authDelay: Duration.zero,
                      ),
                    ),
                  ),
                  child: const Text('Open forgot password'),
                ),
              ),
            ),
          ),
        ),
      );

      // Top bar Back pops.
      await tester.tap(find.text('Open forgot password'));
      await tester.pumpAndSettle();
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(ForgotPasswordScreen), findsNothing);

      // Confirmation Back to sign in pops too.
      await tester.tap(find.text('Open forgot password'));
      await tester.pumpAndSettle();
      await _enterEmail(tester, 'pop@example.com');
      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-submit-button')),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-back-to-sign-in-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordScreen), findsNothing);
      expect(find.text('Open forgot password'), findsOneWidget);
    });
  });

  group('ForgotPasswordScreen responsiveness and themes', () {
    testWidgets(
        'form and confirmation states render without overflow at all '
        'tested sizes', (WidgetTester tester) async {
      addTearDown(tester.view.reset);

      const List<Size> sizes = <Size>[
        Size(320, 568),
        Size(360, 640),
        Size(640, 360),
        Size(840, 500),
        Size(1280, 800),
      ];

      for (final Size size in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        // Form state.
        await tester.pumpWidget(_wrap(
          ForgotPasswordScreen(
            key: ValueKey<String>('fp-form-${size.width}x${size.height}'),
            onBack: () {},
            authDelay: Duration.zero,
          ),
        ));
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'Form overflowed at size $size',
        );
        expect(find.text('Forgot password?'), findsOneWidget);

        // Confirmation state (including a long email address).
        await _enterEmail(
          tester,
          'longer.email.address+tag@example-company.co.in',
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('forgot-submit-button')),
        );
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'Confirmation overflowed at size $size',
        );
        expect(find.text('Reset link ready (demo)'), findsOneWidget);
        expect(
          find.byKey(const Key('forgot-back-to-sign-in-button')),
          findsOneWidget,
        );
      }
    });

    testWidgets('renders cleanly in dark theme in both states',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        const ForgotPasswordScreen(authDelay: Duration.zero),
        theme: AppTheme.dark,
      ));
      await tester.pumpAndSettle();

      final Text title = tester.widget<Text>(find.text('Forgot password?'));
      expect(title.style?.color, AppColors.white);

      await _enterEmail(tester, 'dark@example.com');
      await _tapVisible(
        tester,
        find.byKey(const Key('forgot-submit-button')),
      );
      await tester.pumpAndSettle();

      final Text confirmTitle = tester.widget<Text>(
        find.text('Reset link ready (demo)'),
      );
      expect(confirmTitle.style?.color, AppColors.white);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets(
      'SalaryScopeApp flows Login -> Forgot password -> confirmation '
      '-> Back to sign in', (WidgetTester tester) async {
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

    // Tap Forgot password? on Login -> ForgotPasswordScreen pushed.
    await _tapVisible(
      tester,
      find.byKey(const Key('login-forgot-password-button')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);

    // Demo email -> submit -> confirmation.
    await _tapVisible(
      tester,
      find.byKey(const Key('forgot-use-demo-email-button')),
    );
    await _tapVisible(
      tester,
      find.byKey(const Key('forgot-submit-button')),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('Reset link ready (demo)'), findsOneWidget);

    // Back to sign in returns to LoginScreen.
    await _tapVisible(
      tester,
      find.byKey(const Key('forgot-back-to-sign-in-button')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
