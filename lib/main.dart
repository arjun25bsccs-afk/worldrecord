import 'package:material_ui/material_ui.dart';

import 'navigation/app_routes.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/theme.dart';

void main() {
  runApp(const SalaryScopeApp());
}

/// Root widget for Salary Scope.
///
/// Startup flow:
/// [SplashScreen] -> [OnboardingScreen] -> [LoginScreen] -> [MainNavigationScreen].
///
/// Onboarding is pushed onto splash (splash replaces itself), onboarding
/// completion pushes login so Back can return to onboarding, and login
/// replaces itself with [postLoginBuilder] (defaulting to [MainNavigationScreen])
/// on sign-in so Back does not return to the login form. Pass
/// [postSplashBuilder] or [postLoginBuilder] to override those destinations.
class SalaryScopeApp extends StatefulWidget {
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

  /// Custom destination after a successful login. Defaults to
  /// [MainNavigationScreen] (Home, Benchmark, Compare, Trends, Profile).
  final WidgetBuilder? postLoginBuilder;

  @override
  State<SalaryScopeApp> createState() => _SalaryScopeAppState();
}

class _SalaryScopeAppState extends State<SalaryScopeApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Salary Scope',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: SplashScreen(
        duration: widget.splashDuration ?? const Duration(milliseconds: 1600),
        nextScreenBuilder: widget.postSplashBuilder ?? _buildOnboarding,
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
              nextScreenBuilder: (BuildContext dashboardContext) =>
                  widget.postLoginBuilder?.call(dashboardContext) ??
                  _buildDashboard(dashboardContext),
            ),
            settings: const RouteSettings(name: '/register'),
          ),
        );
      },
      nextScreenBuilder: (BuildContext dashboardContext) =>
          widget.postLoginBuilder?.call(dashboardContext) ??
          _buildDashboard(dashboardContext),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    return MainNavigationScreen(
      initialThemeMode: _themeMode,
      onThemeModeChanged: _setThemeMode,
      onSignOut: () {
        Navigator.of(context).pushAndRemoveUntil<void>(
          AppPageRoutes.fade<void>(
            builder: _buildLogin,
            settings: const RouteSettings(name: '/login'),
          ),
          (Route<dynamic> route) => false,
        );
      },
    );
  }
}
