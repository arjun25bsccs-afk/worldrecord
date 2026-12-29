import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/salary_distribution.dart';

/// Reusable horizontal range-distribution chart showing each group's
/// **Minimum**, **Average** and **Maximum** salary on a shared axis scale.
///
/// Uses a native Flutter `CustomPainter` (`SalaryRangeBandPainter`) for the
/// min–max band, average marker and optional reference-salary guide line, plus
/// Flutter `Text` widgets for readable values and labels. Purely offline and
/// free of third-party chart packages.
class SalaryRangeDistributionChart extends StatelessWidget {
  const SalaryRangeDistributionChart({
    super.key,
    required this.points,
    this.currencyCode = 'INR',
    this.referenceSalary,
    this.showReferenceSalary = true,
    this.onDark = false,
    this.onPointSelected,
  });

  final List<SalaryDistributionPoint> points;
  final String currencyCode;

  /// Optional salary overlay (e.g. user's entered pay or segment median)
  /// drawn as a dashed vertical guide across every range row.
  final double? referenceSalary;
  final bool showReferenceSalary;
  final bool onDark;
  final ValueChanged<SalaryDistributionPoint>? onPointSelected;

  bool get _hasReference =>
      showReferenceSalary &&
      referenceSalary != null &&
      referenceSalary!.isFinite;

  @override
  Widget build(BuildContext context) {
    final bool darkSurface =
        onDark || Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = darkSurface ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        darkSurface ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    if (points.isEmpty) {
      return Padding(
        key: const Key('salary-range-dist-empty'),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Text(
          'No salary distribution ranges available.',
          style: AppTypography.bodySmall.copyWith(color: bodyColor),
        ),
      );
    }

    double rawMax = _hasReference ? math.max(0, referenceSalary!) : 0;
    for (final SalaryDistributionPoint point in points) {
      rawMax = math.max(rawMax, point.max);
    }
    final double axisMax = SalaryDistributionScale.niceAxisMax(rawMax);

    final Color trackColor =
        darkSurface ? AppColors.darkSurfaceElevated : AppColors.surfaceMuted;
    final Color bandColor = darkSurface
        ? AppColors.tealLight.withValues(alpha: 0.22)
        : AppColors.tealSoft;
    final Color bandBorderColor =
        darkSurface ? AppColors.tealLight : AppColors.teal;
    final Color averageColor =
        darkSurface ? AppColors.tealLight : AppColors.tealDark;
    final Color referenceColor = darkSurface ? AppColors.white : AppColors.navy;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            _legendItem(
              child: Container(
                width: 18,
                height: 10,
                decoration: BoxDecoration(
                  color: bandColor,
                  borderRadius: AppRadii.radiusXs,
                  border: Border.all(color: bandBorderColor),
                ),
              ),
              label: 'Min–max band',
              textColor: bodyColor,
            ),
            _legendItem(
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: averageColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: trackColor, width: 1.5),
                ),
              ),
              label: 'Average marker',
              textColor: bodyColor,
            ),
            if (_hasReference)
              _legendItem(
                child: Container(
                  width: 2,
                  height: 12,
                  color: referenceColor,
                ),
                label: 'Reference salary',
                textColor: bodyColor,
              ),
          ],
        ),
        AppSpacing.vGapSm,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              CurrencyFormatter.compact(0, currencyCode),
              style: AppTypography.labelSmall.copyWith(color: bodyColor),
            ),
            Flexible(
              child: Text(
                'Scale up to ${CurrencyFormatter.compact(axisMax, currencyCode)}',
                textAlign: TextAlign.right,
                maxLines: 2,
                softWrap: true,
                style: AppTypography.labelSmall.copyWith(color: bodyColor),
              ),
            ),
          ],
        ),
        AppSpacing.vGapXxs,
        for (int i = 0; i < points.length; i++) ...<Widget>[
          if (i > 0) AppSpacing.vGapSm,
          _buildRow(
            points[i],
            axisMax: axisMax,
            darkSurface: darkSurface,
            trackColor: trackColor,
            bandColor: bandColor,
            bandBorderColor: bandBorderColor,
            averageColor: averageColor,
            referenceColor: referenceColor,
            titleColor: titleColor,
            bodyColor: bodyColor,
          ),
        ],
      ],
    );
  }

  Widget _legendItem({
    required Widget child,
    required String label,
    required Color textColor,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        child,
        AppSpacing.hGapXxs,
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            softWrap: true,
            style: AppTypography.labelSmall.copyWith(color: textColor),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(
    SalaryDistributionPoint point, {
    required double axisMax,
    required bool darkSurface,
    required Color trackColor,
    required Color bandColor,
    required Color bandBorderColor,
    required Color averageColor,
    required Color referenceColor,
    required Color titleColor,
    required Color bodyColor,
  }) {
    final double minF = SalaryDistributionScale.fraction(point.min, axisMax);
    final double maxF = SalaryDistributionScale.fraction(point.max, axisMax);
    final double avgF =
        SalaryDistributionScale.fraction(point.average, axisMax);
    final double? refF = _hasReference
        ? SalaryDistributionScale.fraction(referenceSalary!, axisMax)
        : null;

    Widget content = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                point.label,
                maxLines: 2,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleSmall.copyWith(color: titleColor),
              ),
              if (point.wasConverted)
                Text(
                  '${point.nativeCurrency} → $currencyCode',
                  style: AppTypography.labelSmall.copyWith(color: bodyColor),
                ),
            ],
          ),
          AppSpacing.vGapXxs,
          Semantics(
            label: point.semanticSummaryIn(currencyCode),
            child: SizedBox(
              width: double.infinity,
              height: 28,
              child: CustomPaint(
                key: Key('salary-range-dist-canvas-${point.id}'),
                painter: SalaryRangeBandPainter(
                  minFraction: minF,
                  maxFraction: maxF,
                  averageFraction: avgF,
                  referenceFraction: refF,
                  trackColor: trackColor,
                  bandColor: bandColor,
                  bandBorderColor: bandBorderColor,
                  averageColor: averageColor,
                  averageRingColor:
                      darkSurface ? AppColors.navy : AppColors.white,
                  referenceColor: referenceColor,
                ),
              ),
            ),
          ),
          AppSpacing.vGapXxs,
          Row(
            children: <Widget>[
              for (int m = 0;
                  m < SalaryDistributionMetric.values.length;
                  m++) ...<Widget>[
                if (m > 0) const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          SalaryDistributionMetric.values[m].label,
                          maxLines: 1,
                          softWrap: false,
                          style: AppTypography.labelSmall.copyWith(
                            color: bodyColor,
                          ),
                        ),
                      ),
                      AppSpacing.vGapXxs,
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          CurrencyFormatter.compact(
                            point.valueFor(SalaryDistributionMetric.values[m]),
                            currencyCode,
                          ),
                          key: Key(
                            'salary-range-dist-${point.id}-'
                            '${SalaryDistributionMetric.values[m].name}',
                          ),
                          maxLines: 1,
                          softWrap: false,
                          style: AppTypography.bodySmall.copyWith(
                            color: titleColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );

    return Tooltip(
      message: point.compactSummaryIn(currencyCode),
      child: onPointSelected == null
          ? content
          : GestureDetector(
              key: Key('salary-range-dist-row-${point.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onPointSelected!(point),
              child: content,
            ),
    );
  }
}

/// Paints one horizontal salary distribution row: track, floating min–max
/// band, average dot and optional dashed reference salary guide.
class SalaryRangeBandPainter extends CustomPainter {
  const SalaryRangeBandPainter({
    required this.minFraction,
    required this.maxFraction,
    required this.averageFraction,
    required this.referenceFraction,
    required this.trackColor,
    required this.bandColor,
    required this.bandBorderColor,
    required this.averageColor,
    required this.averageRingColor,
    required this.referenceColor,
  });

  final double minFraction;
  final double maxFraction;
  final double averageFraction;
  final double? referenceFraction;
  final Color trackColor;
  final Color bandColor;
  final Color bandBorderColor;
  final Color averageColor;
  final Color averageRingColor;
  final Color referenceColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final double centerY = size.height / 2;
    final double trackHeight = math.min(14.0, size.height);
    final Rect trackRect = Rect.fromLTWH(
      0,
      centerY - trackHeight / 2,
      size.width,
      trackHeight,
    );
    final Radius pillRadius = Radius.circular(trackHeight / 2);

    canvas.drawRRect(
      RRect.fromRectAndRadius(trackRect, pillRadius),
      Paint()..color = trackColor,
    );

    final double startX = size.width * minFraction.clamp(0.0, 1.0);
    final double rawEndX = size.width * maxFraction.clamp(0.0, 1.0);
    final double endX = math.min(
      size.width,
      math.max(startX + 4.0, rawEndX),
    );
    final double bandLeft =
        math.min(startX, size.width - 4.0).clamp(0.0, size.width);
    final Rect bandRect = Rect.fromLTRB(
      bandLeft,
      centerY - trackHeight / 2,
      math.max(bandLeft + 4.0, endX).clamp(0.0, size.width),
      centerY + trackHeight / 2,
    );
    final RRect bandRRect = RRect.fromRectAndRadius(bandRect, pillRadius);
    canvas.drawRRect(bandRRect, Paint()..color = bandColor);
    canvas.drawRRect(
      bandRRect,
      Paint()
        ..color = bandBorderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Average marker (ringed dot).
    final double avgX = (size.width * averageFraction.clamp(0.0, 1.0))
        .clamp(8.0, math.max(8.0, size.width - 8.0));
    canvas.drawCircle(
        Offset(avgX, centerY), 7.5, Paint()..color = averageRingColor);
    canvas.drawCircle(
        Offset(avgX, centerY), 5.5, Paint()..color = averageColor);

    // Optional dashed reference salary guide.
    if (referenceFraction != null) {
      final double refX = (size.width * referenceFraction!.clamp(0.0, 1.0))
          .clamp(2.0, math.max(2.0, size.width - 2.0));
      final Paint refPaint = Paint()
        ..color = referenceColor
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (double y = 0; y < size.height; y += 6) {
        canvas.drawLine(
          Offset(refX, y),
          Offset(refX, math.min(size.height, y + 3.5)),
          refPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant SalaryRangeBandPainter oldDelegate) =>
      oldDelegate.minFraction != minFraction ||
      oldDelegate.maxFraction != maxFraction ||
      oldDelegate.averageFraction != averageFraction ||
      oldDelegate.referenceFraction != referenceFraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.bandColor != bandColor ||
      oldDelegate.bandBorderColor != bandBorderColor ||
      oldDelegate.averageColor != averageColor ||
      oldDelegate.averageRingColor != averageRingColor ||
      oldDelegate.referenceColor != referenceColor;
}
