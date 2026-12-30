import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../navigation/app_routes.dart';
import '../theme/theme.dart';
import '../widgets/app_logo.dart';

/// Salary Scope splash screen.
///
/// Displays the navy/teal/white brand mark, application name, tagline and an
/// animated progress bar while [initialize] runs (up to at least [duration]).
///
/// When finished, transitions once via a cross-fade route to
/// [nextScreenBuilder] (e.g. onboarding or login), replacing the splash route so
/// pressing Back does not return to the splash screen.
///
/// For dynamic routing (e.g. show onboarding on first run, otherwise login),
/// pass [onFinished] instead and let the caller navigate or swap its state; when
/// both are supplied, [onFinished] takes precedence. If neither is supplied, the
/// splash simply remains visible after completion.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.nextScreenBuilder,
    this.onFinished,
    this.initialize,
    this.duration = const Duration(milliseconds: 1600),
    this.transitionDuration = const Duration(milliseconds: 380),
    this.tagline = 'Know your worth. Negotiate with confidence.',
    this.footerText = 'Offline-first · Your salary data stays on this device',
  });

  /// Builds the destination screen (onboarding or login) after the splash.
  final WidgetBuilder? nextScreenBuilder;

  /// Optional callback invoked on completion instead of pushing
  /// [nextScreenBuilder]. Lets callers choose onboarding vs. login dynamically.
  final VoidCallback? onFinished;

  /// Optional async startup work (e.g. opening local storage) performed in
  /// parallel with [duration]. Completion waits for both. Errors are caught so
  /// startup never traps the user on the splash screen.
  final FutureOr<void> Function()? initialize;

  /// Minimum time the splash branding stays on screen.
  final Duration duration;

  /// Duration of the cross-fade transition to [nextScreenBuilder].
  final Duration transitionDuration;

  /// Tagline shown beneath the application name (null hides it).
  final String? tagline;

  /// Small offline/privacy reassurance line near the bottom (null hides it).
  final String? footerText;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _progressController;
  Timer? _durationTimer;

  bool _minimumDurationElapsed = false;
  bool _initializationComplete = true;
  bool _completed = false;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();

    final bool hasDuration = widget.duration > Duration.zero;
    _progressController = AnimationController(
      vsync: this,
      duration: hasDuration ? widget.duration : const Duration(milliseconds: 1),
      value: hasDuration ? 0 : 1,
    );

    final FutureOr<void> Function()? init = widget.initialize;
    if (init != null) {
      _initializationComplete = false;
      Future<void>.sync(init).then<void>(
        (_) {
          _initializationComplete = true;
          _maybeComplete();
        },
        onError: (Object _) {
          // Never block startup on a non-fatal init error.
          _initializationComplete = true;
          _maybeComplete();
        },
      );
    }

    if (!hasDuration) {
      _minimumDurationElapsed = true;
      // Defer completion until after the first frame so navigation never runs
      // during build/initState.
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeComplete());
    } else {
      _durationTimer = Timer(widget.duration, () {
        _minimumDurationElapsed = true;
        _progressController.value = 1;
        _maybeComplete();
      });
      _progressController.forward();
    }
  }

  void _maybeComplete() {
    if (!mounted ||
        _completed ||
        !_minimumDurationElapsed ||
        !_initializationComplete) {
      return;
    }
    _completed = true;

    final VoidCallback? onFinished = widget.onFinished;
    if (onFinished != null) {
      onFinished();
      return;
    }

    final WidgetBuilder? next = widget.nextScreenBuilder;
    if (next != null) {
      Navigator.of(context).pushReplacement<void, void>(
        AppPageRoutes.fade<void>(
          builder: next,
          transitionDuration: widget.transitionDuration,
          settings: const RouteSettings(name: '/post-splash'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    _entranceController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> markScale =
        Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
      ),
    );
    final Animation<double> markOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );
    final Animation<double> textOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.2, 0.85, curve: Curves.easeOut),
    );
    final Animation<Offset> textSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    final Animation<double> bottomOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
    );

    return Scaffold(
      backgroundColor: AppColors.navyDark,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFF16386B),
              AppColors.navy,
              AppColors.navyDark,
            ],
            stops: <double>[0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const IgnorePointer(
              child: CustomPaint(
                painter: _ScopeRingsPainter(),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool compactHeight = constraints.maxHeight < 420;
                  final double minContentHeight = (constraints.maxHeight -
                          AppSpacing.screenPadding.vertical)
                      .clamp(0.0, double.infinity);
                  return SingleChildScrollView(
                    padding: AppSpacing.screenPadding,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: minContentHeight,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: compactHeight
                                    ? AppSpacing.xs
                                    : AppSpacing.sm,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  FadeTransition(
                                    opacity: markOpacity,
                                    child: ScaleTransition(
                                      scale: markScale,
                                      child: AppLogoMark(
                                        size: compactHeight ? 72 : 112,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: compactHeight
                                        ? AppSpacing.lg
                                        : AppSpacing.xxl,
                                  ),
                                  FadeTransition(
                                    opacity: textOpacity,
                                    child: SlideTransition(
                                      position: textSlide,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Text(
                                            'Salary Scope',
                                            textAlign: TextAlign.center,
                                            style: AppTypography.displayMedium
                                                .copyWith(
                                              color: AppColors.white,
                                              fontSize: 32,
                                              letterSpacing: -0.6,
                                            ),
                                          ),
                                          if (widget.tagline !=
                                              null) ...<Widget>[
                                            AppSpacing.vGapSm,
                                            Text(
                                              widget.tagline!,
                                              textAlign: TextAlign.center,
                                              style: AppTypography.bodyMedium
                                                  .copyWith(
                                                color: AppColors
                                                    .textSecondaryOnDark,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: AppSpacing.lg),
                                          // Short teal brand accent bar.
                                          Container(
                                            width: 44,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color: AppColors.tealLight,
                                              borderRadius: AppRadii.radiusPill,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.lg,
                              bottom: AppSpacing.xl,
                            ),
                            child: FadeTransition(
                              opacity: bottomOpacity,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Semantics(
                                    label: 'Loading Salary Scope',
                                    liveRegion: true,
                                    child: ClipRRect(
                                      borderRadius: AppRadii.radiusPill,
                                      child: SizedBox(
                                        width: 160,
                                        height: 4,
                                        child: ColoredBox(
                                          color: AppColors.white
                                              .withValues(alpha: 0.14),
                                          child: AnimatedBuilder(
                                            animation: _progressController,
                                            builder: (BuildContext context,
                                                Widget? child) {
                                              return Align(
                                                alignment: Alignment.centerLeft,
                                                child: FractionallySizedBox(
                                                  widthFactor:
                                                      _progressController.value
                                                          .clamp(0.0, 1.0),
                                                  child: child,
                                                ),
                                              );
                                            },
                                            child: const ColoredBox(
                                              color: AppColors.tealLight,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (widget.footerText != null) ...<Widget>[
                                    AppSpacing.vGapLg,
                                    Text(
                                      widget.footerText!,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textSecondaryOnDark
                                            .withValues(alpha: 0.85),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Subtle concentric "scope" rings behind the logo mark (very low contrast so
/// text and logo remain the clear focal point).
class _ScopeRingsPainter extends CustomPainter {
  const _ScopeRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.42);
    final double base = size.shortestSide;
    final List<double> factors = <double>[0.36, 0.56, 0.78, 1.02];

    for (int i = 0; i < factors.length; i++) {
      final double alpha = 0.075 - (i * 0.015);
      final Paint paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.tealLight.withValues(alpha: alpha);
      canvas.drawCircle(center, base * factors[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScopeRingsPainter oldDelegate) => false;
}
