import 'package:material_ui/material_ui.dart';

import 'navigation/app_routes.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/theme.dart';
import 'widgets/widgets.dart';

void main() {
  runApp(const SalaryScopeApp());
}

/// Root widget for Salary Scope.
///
/// Startup flow: [SplashScreen] -> [OnboardingScreen] -> post-onboarding
/// destination (login/home screens are implemented in later milestones).
/// Pass [postSplashBuilder] to override what follows the splash screen.
class SalaryScopeApp extends StatelessWidget {
  const SalaryScopeApp({
    super.key,
    this.postSplashBuilder,
    this.splashDuration,
  });

  /// Custom post-splash destination. Defaults to [OnboardingScreen].
  final WidgetBuilder? postSplashBuilder;

  /// Overrides splash minimum display duration (useful in tests).
  final Duration? splashDuration;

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
        nextScreenBuilder: postSplashBuilder ??
            (BuildContext pageContext) => OnboardingScreen(
                  onFinished: () {
                    Navigator.of(pageContext).pushReplacement<void, void>(
                      AppPageRoutes.fade<void>(
                        builder: (_) => const _PostOnboardingPlaceholder(),
                        settings: const RouteSettings(name: '/post-onboarding'),
                      ),
                    );
                  },
                ),
      ),
    );
  }
}

class _PostOnboardingPlaceholder extends StatelessWidget {
  const _PostOnboardingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: AppTopBar(
        title: 'Salary Scope',
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Text('Onboarding complete'),
      ),
    );
  }
}
