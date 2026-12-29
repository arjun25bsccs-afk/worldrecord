import 'package:material_ui/material_ui.dart';

import 'navigation/app_routes.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/theme.dart';
import 'widgets/widgets.dart';

void main() {
  runApp(const SalaryScopeApp());
}

/// Root widget for Salary Scope.
///
/// Startup flow:
/// [SplashScreen] -> [OnboardingScreen] -> [LoginScreen] -> post-login screen.
///
/// Onboarding is pushed onto splash (splash replaces itself), onboarding
/// completion pushes login so Back can return to onboarding, and login
/// replaces itself with [postLoginBuilder] on sign-in so Back does not return
/// to the login form. Pass [postSplashBuilder] to override what follows splash.
class SalaryScopeApp extends StatelessWidget {
  const SalaryScopeApp({
    super.key,
    this.postSplashBuilder,
    this.splashDuration,
    this.postLoginBuilder,
  });

  /// Custom post-splash destination. Defaults to [OnboardingScreen].
  final WidgetBuilder? postSplashBuilder;

  /// Overrides splash minimum display duration (useful in tests).
  final Duration? splashDuration;

  /// Custom destination after a successful login. Defaults to a minimal
  /// post-login placeholder until home/dashboard milestones land.
  final WidgetBuilder? postLoginBuilder;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Salary Scope',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: SplashScreen(
        duration: splashDuration ?? const Duration(milliseconds: 1600),
        nextScreenBuilder: postSplashBuilder ?? _buildOnboarding,
      ),
    );
  }

  Widget _buildOnboarding(BuildContext pageContext) {
    return OnboardingScreen(
      onFinished: () {
        Navigator.of(pageContext).push<void>(
          AppPageRoutes.fade<void>(
            builder: _buildLogin,
            settings: const RouteSettings(name: '/login'),
          ),
        );
      },
    );
  }

  Widget _buildLogin(BuildContext loginContext) {
    return LoginScreen(
      onForgotPassword: () {
        Navigator.of(loginContext).push<void>(
          AppPageRoutes.fade<void>(
            builder: (_) => const ForgotPasswordScreen(),
            settings: const RouteSettings(name: '/forgot-password'),
          ),
        );
      },
      onCreateAccount: () {
        Navigator.of(loginContext).push<void>(
          AppPageRoutes.fade<void>(
            builder: (BuildContext registerContext) => RegisterScreen(
              onSignIn: () {
                Navigator.of(registerContext).maybePop();
              },
              nextScreenBuilder: (_) =>
                  postLoginBuilder?.call(loginContext) ??
                  const _PostLoginPlaceholder(),
            ),
            settings: const RouteSettings(name: '/register'),
          ),
        );
      },
      nextScreenBuilder: (_) =>
          postLoginBuilder?.call(loginContext) ?? const _PostLoginPlaceholder(),
    );
  }
}

class _PostLoginPlaceholder extends StatelessWidget {
  const _PostLoginPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: AppTopBar(
        title: 'Salary Scope',
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Text('Signed in to Salary Scope'),
      ),
    );
  }
}
