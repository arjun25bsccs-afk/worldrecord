import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Pulsing placeholder block for skeleton loading states (lists, cards, hero
/// metrics). Respects system "disable animations" settings.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius,
  }) : assert(height > 0);

  /// Single text-line placeholder.
  const AppSkeleton.line({
    super.key,
    this.width,
    this.height = 14,
    this.borderRadius,
  }) : assert(height > 0);

  /// Card-sized placeholder block.
  const AppSkeleton.card({
    super.key,
    this.width = double.infinity,
    this.height = 120,
    this.borderRadius,
  }) : assert(height > 0);

  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _opacity = Tween<double>(begin: 1, end: 0.45).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations && _animating) {
      _controller.stop();
      _animating = false;
    } else if (!disableAnimations && !_animating) {
      _controller.repeat(reverse: true);
      _animating = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color baseColor =
        isDark ? AppColors.darkSurfaceElevated : AppColors.surfaceMuted;

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _opacity,
        builder: (BuildContext context, Widget? child) {
          return Opacity(opacity: _opacity.value, child: child);
        },
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: widget.borderRadius ?? AppRadii.radiusSm,
          ),
        ),
      ),
    );
  }
}
