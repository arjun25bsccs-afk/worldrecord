import 'package:material_ui/material_ui.dart';

/// Reusable route transitions for Salary Scope.
///
/// Kept in one place so splash -> onboarding/login and onboarding -> login
/// transitions share identical motion instead of duplicating `PageRouteBuilder`
/// boilerplate across screens.
abstract final class AppPageRoutes {
  /// Smooth cross-fade with a subtle upward settle (`Offset(0, 0.04)` -> zero).
  static PageRoute<T> fade<T>({
    required WidgetBuilder builder,
    Duration transitionDuration = const Duration(milliseconds: 380),
    RouteSettings? settings,
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: transitionDuration,
      reverseTransitionDuration: transitionDuration,
      pageBuilder: (BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation) {
        return Builder(builder: builder);
      },
      transitionsBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        final Animation<double> curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
