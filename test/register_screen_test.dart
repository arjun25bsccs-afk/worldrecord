import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/main.dart';
import 'package:salary_scope/screens/login_screen.dart';
import 'package:salary_scope/screens/register_screen.dart';
import 'package:salary_scope/utils/auth_validators.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget home, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    home: home,
  );
}

EditableText _fieldEditable(WidgetTester tester, String key) {
  return tester.widget<EditableText>(
    find.descendant(
      of: find.byKey(Key(key)),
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

Future<void> _enterVisible(
  WidgetTester tester,
  String key,
  String text,
) async {
  final Finder field = find.byKey(Key(key));
  await tester.ensureVisible(field);
  await tester.pump();
  await tester.enterText(field, text);
  await tester.pump();
}

void main() {
  group('AuthValidators and RegisterScreen validators', () {
    test('fullName requires at least 2 non-whitespace characters', () {
      expect(AuthValidators.fullName(null), 'Enter your full name');
      expect(AuthValidators.fullName('   '), 'Enter your full name');
      expect(
        AuthValidators.fullName('A'),
        'Name must be at least 2 characters',
      );
      expect(AuthValidators.fullName('A B'), isNull);
      expect(AuthValidators.fullName('  Priya Sharma  '), isNull);
    });

    test('confirmPassword requires a non-empty exact match', () {
      expect(
        AuthValidators.confirmPassword('', 'secret1'),
        'Confirm your password',
      );
      expect(
        AuthValidators.confirmPassword('secret2', 'secret1'),
        'Passwords do not match',
      );
      expect(AuthValidators.confirmPassword('secret1', 'secret1'), isNull);
    });

    test('LoginScreen delegates to shared email/password validators', () {
      expect(
        LoginScreen.validateEmail('bad'),
        AuthValidators.email('bad'),
      );
      expect(
        LoginScreen.validatePassword('123'),
        AuthValidators.password('123'),
      );
      expect(LoginScreen.minPasswordLength, AuthValidators.minPasswordLength);
    });
  });

  group('RegisterScreen fields and password visibility', () {
    testWidgets('renders name, email, password and confirm password fields',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        RegisterScreen(authDelay: Duration.zero, onRegistered: (_) {}),
      ));
      await tester.pump();

      expect(find.text('Create your account'), findsOneWidget);
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Email address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
      expect(find.byKey(const Key('register-submit-button')), findsOneWidget);
      expect(
        find.byKey(const Key('register-sign-in-button')),
        findsOneWidget,
      );

      // Both password fields start obscured (2 toggles available).
      expect(
        _fieldEditable(tester, 'register-password-field').obscureText,
        isTrue,
      );
      expect(
        _fieldEditable(tester, 'register-confirm-password-field').obscureText,
        isTrue,
      );
      expect(find.byTooltip('Show text'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('password and confirm password visibility toggle independently',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        RegisterScreen(onRegistered: (_) {}),
      ));
      await tester.pump();

      // Toggle password visibility only.
      await tester.tap(find.byTooltip('Show text').first);
      await tester.pump();
      expect(
        _fieldEditable(tester, 'register-password-field').obscureText,
        isFalse,
      );
      expect(
        _fieldEditable(tester, 'register-confirm-password-field').obscureText,
        isTrue,
      );
      expect(find.byTooltip('Hide text'), findsOneWidget);
      expect(find.byTooltip('Show text'), findsOneWidget);

      // Toggle confirm password visibility too.
      await tester.tap(find.byTooltip('Show text'));
      await tester.pump();
      expect(
        _fieldEditable(tester, 'register-confirm-password-field').obscureText,
        isFalse,
      );
      expect(find.byTooltip('Hide text'), findsNWidgets(2));

      // Hide password again while confirm stays visible.
      await tester.tap(find.byTooltip('Hide text').first);
      await tester.pump();
      expect(
        _fieldEditable(tester, 'register-password-field').obscureText,
        isTrue,
      );
      expect(
        _fieldEditable(tester, 'register-confirm-password-field').obscureText,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('RegisterScreen validation and demo submit', () {
    testWidgets('empty form shows all four field errors and blocks submit',
        (WidgetTester tester) async {
      final List<String> registered = <String>[];

      await tester.pumpWidget(_wrap(
        RegisterScreen(
          authDelay: const Duration(milliseconds: 100),
          onRegistered: registered.add,
        ),
      ));
      await tester.pump();

      await _tapVisible(
        tester,
        find.byKey(const Key('register-submit-button')),
      );

      expect(find.text('Enter your full name'), findsOneWidget);
      expect(find.text('Enter your email address'), findsOneWidget);
      expect(find.text('Enter your password'), findsOneWidget);
      expect(find.text('Confirm your password'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(registered, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('rejects invalid name, email, short password and mismatch',
        (WidgetTester tester) async {
      final List<String> registered = <String>[];

      await tester.pumpWidget(_wrap(
        RegisterScreen(
          authDelay: const Duration(milliseconds: 100),
          onRegistered: registered.add,
        ),
      ));
      await tester.pump();

      await _enterVisible(tester, 'register-name-field', 'A');
      await _enterVisible(tester, 'register-email-field', 'not-an-email');
      await _enterVisible(tester, 'register-password-field', '123');
      await _enterVisible(tester, 'register-confirm-password-field', '456');

      await _tapVisible(
        tester,
        find.byKey(const Key('register-submit-button')),
      );

      expect(
        find.text('Name must be at least 2 characters'),
        findsOneWidget,
      );
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(
        find.text('Password must be at least 6 characters'),
        findsOneWidget,
      );
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(registered, isEmpty);
    });

    testWidgets(
        'mismatch clears when password is edited to match and '
        'valid submit calls onRegistered once with trimmed email',
        (WidgetTester tester) async {
      final List<String> registered = <String>[];

      await tester.pumpWidget(_wrap(
        RegisterScreen(
          authDelay: const Duration(milliseconds: 120),
          onRegistered: registered.add,
        ),
      ));
      await tester.pump();

      await _enterVisible(tester, 'register-name-field', '  Priya Nair  ');
      await _enterVisible(
        tester,
        'register-email-field',
        '  priya.nair@example.com  ',
      );
      await _enterVisible(tester, 'register-password-field', 'secret1');
      await _enterVisible(tester, 'register-confirm-password-field', 'secret2');

      await _tapVisible(
        tester,
        find.byKey(const Key('register-submit-button')),
      );
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(registered, isEmpty);

      // Edit password to match confirm -> mismatch error clears live.
      await _enterVisible(tester, 'register-password-field', 'secret2');
      expect(find.text('Passwords do not match'), findsNothing);

      // Submit with matching values.
      await _tapVisible(
        tester,
        find.byKey(const Key('register-submit-button')),
      );
      expect(find.text('Creating account...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(registered, <String>['priya.nair@example.com']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('confirm password keyboard Done action submits',
        (WidgetTester tester) async {
      final List<String> registered = <String>[];

      await tester.pumpWidget(_wrap(
        RegisterScreen(
          authDelay: const Duration(milliseconds: 80),
          onRegistered: registered.add,
        ),
      ));
      await tester.pump();

      await _enterVisible(tester, 'register-name-field', 'Rohan Mehta');
      await _enterVisible(tester, 'register-email-field', 'rohan@example.com');
      await _enterVisible(tester, 'register-password-field', 'pass1234');
      await _enterVisible(
          tester, 'register-confirm-password-field', 'pass1234');

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pumpAndSettle();

      expect(registered, <String>['rohan@example.com']);
    });
  });

  group('RegisterScreen navigation', () {
    testWidgets('Back button and Sign in footer pop back to previous route',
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
                      builder: (_) => const RegisterScreen(),
                    ),
                  ),
                  child: const Text('Open register'),
                ),
              ),
            ),
          ),
        ),
      );

      // Back button path.
      await tester.tap(find.text('Open register'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsNothing);

      // Sign in footer path.
      await tester.tap(find.text('Open register'));
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const Key('register-sign-in-button')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsNothing);
      expect(find.text('Open register'), findsOneWidget);
    });

    testWidgets('custom onBack and onSignIn callbacks take precedence',
        (WidgetTester tester) async {
      int backCalls = 0;
      int signInCalls = 0;

      await tester.pumpWidget(_wrap(
        RegisterScreen(
          onBack: () => backCalls++,
          onSignIn: () => signInCalls++,
        ),
      ));
      await tester.pump();

      await tester.tap(find.byTooltip('Back'));
      await tester.pump();
      expect(backCalls, 1);

      await _tapVisible(
        tester,
        find.byKey(const Key('register-sign-in-button')),
      );
      expect(signInCalls, 1);
    });

    testWidgets('nextScreenBuilder replaces register route on success',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        RegisterScreen(
          authDelay: const Duration(milliseconds: 100),
          nextScreenBuilder: (_) => const Scaffold(
            body: Center(child: Text('Welcome onboard destination')),
          ),
        ),
      ));
      await tester.pump();

      await _enterVisible(tester, 'register-name-field', 'Kiran Rao');
      await _enterVisible(tester, 'register-email-field', 'kiran@example.com');
      await _enterVisible(tester, 'register-password-field', 'abcdef');
      await _enterVisible(tester, 'register-confirm-password-field', 'abcdef');
      await _tapVisible(
        tester,
        find.byKey(const Key('register-submit-button')),
      );

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterScreen), findsNothing);
      expect(find.text('Welcome onboard destination'), findsOneWidget);
      final NavigatorState navigator =
          tester.state<NavigatorState>(find.byType(Navigator).first);
      expect(navigator.canPop(), isFalse);
      expect(tester.takeException(), isNull);
    });
  });

  group('RegisterScreen responsiveness and themes', () {
    testWidgets('renders without overflow at compact, landscape and wide sizes',
        (WidgetTester tester) async {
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

        await tester.pumpWidget(_wrap(
          RegisterScreen(
            key: ValueKey<String>('reg-${size.width}x${size.height}'),
            onBack: () {},
            onRegistered: (_) {},
          ),
        ));
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'RegisterScreen overflowed at size $size',
        );
        expect(find.text('Create your account'), findsOneWidget);
        expect(find.text('Full name'), findsOneWidget);
        expect(find.text('Email address'), findsOneWidget);
        expect(find.text('Password'), findsOneWidget);
        expect(find.text('Confirm password'), findsOneWidget);
      }
    });

    testWidgets('renders cleanly in dark theme without overflow',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        RegisterScreen(onBack: () {}, onRegistered: (_) {}),
        theme: AppTheme.dark,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Create your account'), findsOneWidget);
      final Text title = tester.widget<Text>(find.text('Create your account'));
      expect(title.style?.color, AppColors.white);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Login links to Register and supports switching back',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LoginScreen(
          authDelay: Duration.zero,
          onCreateAccount: null,
          onSignedIn: (_) {},
        ),
      ),
    );
    // Without onCreateAccount, footer link is hidden.
    expect(find.byKey(const Key('login-create-account-button')), findsNothing);

    // Full app flow through Login -> Register -> Back -> Register -> Submit.
    await tester.pumpWidget(
      SalaryScopeApp(
        splashDuration: const Duration(milliseconds: 100),
        postLoginBuilder: (_) => const Scaffold(
          body: Center(child: Text('Post auth home')),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onboarding-skip-button')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(const Key('login-create-account-button')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);

    // Back returns to Login.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);

    // Open Register again and complete demo registration.
    await _tapVisible(
      tester,
      find.byKey(const Key('login-create-account-button')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);

    await _enterVisible(tester, 'register-name-field', 'Meera Iyer');
    await _enterVisible(tester, 'register-email-field', 'meera@example.com');
    await _enterVisible(tester, 'register-password-field', 'salary123');
    await _enterVisible(tester, 'register-confirm-password-field', 'salary123');
    await _tapVisible(
      tester,
      find.byKey(const Key('register-submit-button')),
    );

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsNothing);
    expect(find.text('Post auth home'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
