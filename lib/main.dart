import 'package:material_ui/material_ui.dart';

import 'screens/splash_screen.dart';
import 'theme/theme.dart';
import 'widgets/widgets.dart';

void main() {
  runApp(const SalaryScopeApp());
}

/// Root widget for Salary Scope.
///
/// Starts at [SplashScreen], which transitions to onboarding/login once those
/// screens land. Pass [postSplashBuilder] to supply a destination directly.
class SalaryScopeApp extends StatelessWidget {
  const SalaryScopeApp({
    super.key,
    this.postSplashBuilder,
    this.splashDuration,
  });

  /// Custom post-splash destination (e.g. onboarding or login). Until those
  /// milestones are implemented, defaults to a minimal branded placeholder.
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
        nextScreenBuilder:
            postSplashBuilder ?? (_) => const _PostSplashPlaceholder(),
      ),
    );
  }
}

class _PostSplashPlaceholder extends StatelessWidget {
  const _PostSplashPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: AppTopBar(
        title: 'Salary Scope',
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Text('Welcome to Salary Scope'),
      ),
    );
  }
}
