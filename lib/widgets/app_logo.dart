import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Canonical Salary Scope brand mark (vector badge, no image assets).
///
/// Reusable across splash, onboarding, login and app bars so brand graphics are
/// never redrawn or duplicated. Renders crisply at any size and works offline.
class AppLogoMark extends StatelessWidget {
  const AppLogoMark({
    super.key,
    this.size = 96,
    this.elevated = true,
  }) : assert(size > 0);

  /// Width and height of the square rounded badge in logical pixels.
  final double size;

  /// Whether to draw a soft navy drop shadow under the badge.
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final double radius = size * 0.27;
    return Semantics(
      label: 'Salary Scope logo',
      image: true,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.navyLight,
              AppColors.navy,
              AppColors.navyDark,
            ],
            stops: <double>[0.0, 0.58, 1.0],
          ),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: AppColors.tealLight.withValues(alpha: 0.35),
          ),
          boxShadow: elevated
              ? <BoxShadow>[
                  BoxShadow(
                    color: AppColors.navyDark.withValues(alpha: 0.35),
                    blurRadius: size * 0.24,
                    offset: Offset(0, size * 0.08),
                  ),
                ]
              : null,
        ),
        child: const CustomPaint(
          painter: _SalaryGlyphPainter(),
        ),
      ),
    );
  }
}

class _SalaryGlyphPainter extends CustomPainter {
  const _SalaryGlyphPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Three ascending rounded bars (benchmark salary bands).
    final double barWidth = w * 0.25;
    final double barStep = w * 0.375;
    final double radius = barWidth * 0.32;
    final List<double> heights = <double>[0.36, 0.55, 0.76];
    final List<double> alphas = <double>[0.82, 0.92, 1.0];

    for (int i = 0; i < heights.length; i++) {
      final double left = i * barStep;
      final double barH = h * heights[i];
      final Paint barPaint = Paint()
        ..color = AppColors.white.withValues(alpha: alphas[i])
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, h - barH, barWidth, barH),
          Radius.circular(radius),
        ),
        barPaint,
      );
    }

    // Ascending teal trend arrow above the bars (negotiation growth).
    final Paint linePaint = Paint()
      ..color = AppColors.tealLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path trend = Path()
      ..moveTo(w * 0.05, h * 0.50)
      ..lineTo(w * 0.43, h * 0.31)
      ..lineTo(w * 0.62, h * 0.39)
      ..lineTo(w * 0.94, h * 0.05);

    canvas.drawPath(trend, linePaint);

    // Arrowhead pointing up-right at the final vertex.
    final Offset tip = Offset(w * 0.94, h * 0.05);
    final Path head = Path()
      ..moveTo(tip.dx - w * 0.27, tip.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(tip.dx, tip.dy + h * 0.27)
      ..close();

    canvas.drawPath(
      head,
      Paint()..color = AppColors.tealLight,
    );
  }

  @override
  bool shouldRepaint(covariant _SalaryGlyphPainter oldDelegate) => false;
}

/// Full Salary Scope brand lockup: [AppLogoMark] + application name + optional
/// tagline. Use [onDark] on navy/teal surfaces so text is white/high-contrast.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.markSize = 88,
    this.showName = true,
    this.onDark = false,
    this.nameStyle,
    this.tagline,
    this.taglineStyle,
  }) : _vertical = true;

  /// Horizontal lockup (mark on left, text on right) for app bars/headers.
  const AppLogo.horizontal({
    super.key,
    this.markSize = 40,
    this.showName = true,
    this.onDark = false,
    this.nameStyle,
    this.tagline,
    this.taglineStyle,
  }) : _vertical = false;

  final double markSize;
  final bool showName;
  final bool onDark;
  final TextStyle? nameStyle;
  final String? tagline;
  final TextStyle? taglineStyle;

  final bool _vertical;

  @override
  Widget build(BuildContext context) {
    final bool darkSurface =
        onDark || Theme.of(context).brightness == Brightness.dark;
    final Color nameColor = darkSurface ? AppColors.white : AppColors.navy;
    final Color taglineColor =
        darkSurface ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    final Widget mark = AppLogoMark(size: markSize);

    final List<Widget> textChildren = <Widget>[
      if (showName)
        Text(
          'Salary Scope',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: nameStyle ??
              (markSize >= 64
                      ? AppTypography.displayMedium
                      : AppTypography.headlineSmall)
                  .copyWith(color: nameColor),
        ),
      if (tagline != null) ...<Widget>[
        if (showName) AppSpacing.vGapXs,
        Text(
          tagline!,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: _vertical ? TextAlign.center : TextAlign.start,
          style: taglineStyle ??
              AppTypography.bodyMedium.copyWith(color: taglineColor),
        ),
      ],
    ];

    if (!_vertical) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          mark,
          if (showName || tagline != null) ...<Widget>[
            AppSpacing.hGapSm,
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: textChildren,
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        mark,
        if (showName || tagline != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xl),
          ...textChildren,
        ],
      ],
    );
  }
}
