import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../../widgets/app_card.dart';
import 'onboarding_page_data.dart';

/// Vector illustration for an onboarding page (offline-safe, resolution
/// independent). Uses the same theme colors and `AppCard` surfaces as the rest
/// of the app rather than static screenshots.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.visual,
  });

  final OnboardingVisual visual;

  @override
  Widget build(BuildContext context) {
    switch (visual) {
      case OnboardingVisual.overview:
        return const _OverviewIllustration();
      case OnboardingVisual.benchmark:
        return const _BenchmarkIllustration();
      case OnboardingVisual.privacy:
        return const _PrivacyIllustration();
      case OnboardingVisual.features:
        // The features page renders its 2x2 feature grid as the hero visual.
        return const SizedBox.shrink();
    }
  }
}

class _OverviewIllustration extends StatelessWidget {
  const _OverviewIllustration();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: AppCard.hero(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: <Widget>[
                Text(
                  'Median pay snapshot',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondaryOnDark,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.25),
                    borderRadius: AppRadii.radiusPill,
                  ),
                  child: Text(
                    'Sample',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.tealLight,
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.vGapSm,
            Text(
              '₹24.5 L / yr',
              style: AppTypography.amountMedium.copyWith(
                color: AppColors.white,
                fontSize: 30,
              ),
            ),
            AppSpacing.vGapLg,
            const SizedBox(
              width: double.infinity,
              height: 12,
              child: CustomPaint(painter: _RangeTrackPainter()),
            ),
            AppSpacing.vGapXs,
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: AppSpacing.xxs,
              children: <Widget>[
                Text(
                  'P25',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondaryOnDark,
                  ),
                ),
                Text(
                  'Median',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.white,
                  ),
                ),
                Text(
                  'P75',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondaryOnDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RangeTrackPainter extends CustomPainter {
  const _RangeTrackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Rect trackRect = Offset.zero & size;
    final RRect track = RRect.fromRectAndRadius(
      trackRect,
      Radius.circular(size.height / 2),
    );

    canvas.drawRRect(
      track,
      Paint()..color = AppColors.white.withValues(alpha: 0.16),
    );

    // Teal highlight band spanning P25 -> P75.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(size.width * 0.18, 0, size.width * 0.64, size.height),
        topLeft: const Radius.circular(12),
        bottomLeft: const Radius.circular(12),
        topRight: const Radius.circular(12),
        bottomRight: const Radius.circular(12),
      ),
      Paint()..color = AppColors.teal.withValues(alpha: 0.85),
    );

    // Median marker (white ring + teal core).
    final Offset median = Offset(size.width * 0.52, size.height / 2);
    canvas.drawCircle(median, 7, Paint()..color = AppColors.white);
    canvas.drawCircle(median, 3.5, Paint()..color = AppColors.tealDark);
  }

  @override
  bool shouldRepaint(covariant _RangeTrackPainter oldDelegate) => false;
}

class _BenchmarkIllustration extends StatelessWidget {
  const _BenchmarkIllustration();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color labelColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color medianLabelColor =
        isDark ? AppColors.tealLight : AppColors.tealDark;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.insights_outlined,
                    size: 18, color: AppColors.teal),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Comparable pay distribution',
                    style:
                        AppTypography.labelMedium.copyWith(color: labelColor),
                  ),
                ),
              ],
            ),
            AppSpacing.vGapSm,
            const SizedBox(
              width: double.infinity,
              height: 96,
              child: CustomPaint(painter: _PercentileCurvePainter()),
            ),
            AppSpacing.vGapXs,
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: AppSpacing.xxs,
              children: <Widget>[
                Text(
                  'P25',
                  style: AppTypography.labelSmall.copyWith(color: labelColor),
                ),
                Text(
                  'Median (P50)',
                  style: AppTypography.labelMedium.copyWith(
                    color: medianLabelColor,
                  ),
                ),
                Text(
                  'P75',
                  style: AppTypography.labelSmall.copyWith(color: labelColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PercentileCurvePainter extends CustomPainter {
  const _PercentileCurvePainter();

  static const double _muRatio = 0.5;
  static const double _sigmaRatio = 0.17;

  double _densityAt(double t) {
    final double z = (t - _muRatio) / _sigmaRatio;
    return math.exp(-0.5 * z * z);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double baseY = h - 4;
    final double peakH = h - 16;

    double curveY(double x) => baseY - _densityAt(x / w) * peakH;

    // Baseline.
    canvas.drawLine(
      Offset(0, baseY),
      Offset(w, baseY),
      Paint()
        ..color = AppColors.borderStrong
        ..strokeWidth = 1,
    );

    // Smooth bell curve path + soft teal area fill.
    const int samples = 72;
    final Path fillPath = Path()..moveTo(0, baseY);
    final Path strokePath = Path()..moveTo(0, curveY(0));

    for (int i = 1; i <= samples; i++) {
      final double x = (i / samples) * w;
      final double y = curveY(x);
      fillPath.lineTo(x, y);
      strokePath.lineTo(x, y);
    }
    fillPath
      ..lineTo(w, baseY)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()..color = AppColors.teal.withValues(alpha: 0.14),
    );
    canvas.drawPath(
      strokePath,
      Paint()
        ..color = AppColors.navyLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Percentile vertical guides: P25, P50 (median), P75.
    final double mu = w * _muRatio;
    final double sigma = w * _sigmaRatio;
    final List<double> xs = <double>[
      mu - 0.674 * sigma,
      mu,
      mu + 0.674 * sigma,
    ];

    for (int i = 0; i < xs.length; i++) {
      final double x = xs[i];
      final bool isMedian = i == 1;
      canvas.drawLine(
        Offset(x, baseY),
        Offset(x, curveY(x)),
        Paint()
          ..color = isMedian
              ? AppColors.teal
              : AppColors.navyLight.withValues(alpha: 0.45)
          ..strokeWidth = isMedian ? 2.5 : 1.5,
      );
      if (isMedian) {
        final Offset peak = Offset(x, curveY(x));
        canvas.drawCircle(peak, 5.5, Paint()..color = AppColors.white);
        canvas.drawCircle(peak, 4, Paint()..color = AppColors.teal);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PercentileCurvePainter oldDelegate) => false;
}

class _PrivacyIllustration extends StatelessWidget {
  const _PrivacyIllustration();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: AppCard.accent(
        child: Row(
          children: <Widget>[
            const SizedBox(
              width: 76,
              height: 88,
              child: CustomPaint(painter: _ShieldPainter()),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _AnonymousEntryChip(
                    icon: Icons.lock_outline,
                    label: 'Role + pay band',
                    detail: 'Included',
                    highlight: true,
                  ),
                  AppSpacing.vGapSm,
                  const _AnonymousEntryChip(
                    icon: Icons.person_off_outlined,
                    label: 'Name / email',
                    detail: 'Never shared',
                    highlight: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnonymousEntryChip extends StatelessWidget {
  const _AnonymousEntryChip({
    required this.icon,
    required this.label,
    required this.detail,
    required this.highlight,
  });

  final IconData icon;
  final String label;
  final String detail;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final Color accent = highlight ? AppColors.tealDark : AppColors.navyMuted;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.radiusSm,
        border: Border.all(
          color: highlight
              ? AppColors.teal.withValues(alpha: 0.4)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label,
                    style: AppTypography.labelMedium
                        .copyWith(color: AppColors.navy)),
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(color: accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  const _ShieldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Path shield = Path()
      ..moveTo(w * 0.5, h * 0.04)
      ..lineTo(w * 0.90, h * 0.17)
      ..lineTo(w * 0.88, h * 0.52)
      ..quadraticBezierTo(w * 0.86, h * 0.78, w * 0.5, h * 0.96)
      ..quadraticBezierTo(w * 0.14, h * 0.78, w * 0.12, h * 0.52)
      ..lineTo(w * 0.10, h * 0.17)
      ..close();

    canvas.drawPath(shield, Paint()..color = AppColors.navy);
    canvas.drawPath(
      shield,
      Paint()
        ..color = AppColors.tealLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final Path check = Path()
      ..moveTo(w * 0.32, h * 0.49)
      ..lineTo(w * 0.45, h * 0.62)
      ..lineTo(w * 0.69, h * 0.37);
    canvas.drawPath(
      check,
      Paint()
        ..color = AppColors.tealLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ShieldPainter oldDelegate) => false;
}
