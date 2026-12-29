import 'package:material_ui/material_ui.dart';

import '../models/salary_range.dart';
import '../theme/theme.dart';
import '../utils/currency_formatter.dart';

/// Reusable min–median–max salary distribution bar with a position marker.
///
/// Designed to sit on either light/dark card surfaces or navy hero cards via
/// [onDark]. Labels use compact currency amounts so they never collide on
/// narrow phones.
class SalaryRangeBar extends StatelessWidget {
  const SalaryRangeBar({
    super.key,
    required this.range,
    required this.markerValue,
    this.markerFraction,
    this.onDark = false,
    this.showLabels = true,
  });

  /// Market salary distribution (min, median, max, currency).
  final SalaryRange range;

  /// Compensation value to place on the range (e.g. total compensation).
  final double markerValue;

  /// Optional explicit 0..1 position override (otherwise derived from
  /// [markerValue] within `[range.min, range.max]`).
  final double? markerFraction;

  /// Set true when placed on a navy/dark hero surface.
  final bool onDark;

  /// Whether to show min / median / max labels under the bar.
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final bool darkSurface =
        onDark || Theme.of(context).brightness == Brightness.dark;
    final double spread = range.spread;
    final double rawFraction = markerFraction ??
        (spread > 0 ? (markerValue - range.min) / spread : 0.5);
    final double fraction = rawFraction.clamp(0.0, 1.0);

    final Color trackColor = darkSurface
        ? AppColors.white.withValues(alpha: 0.16)
        : AppColors.surfaceMuted;
    final Color fillColor = darkSurface ? AppColors.tealLight : AppColors.teal;
    final Color labelColor =
        darkSurface ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color medianLabelColor = darkSurface
        ? AppColors.white
        : (Theme.of(context).brightness == Brightness.dark
            ? AppColors.white
            : AppColors.navy);

    const double markerSize = 18;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double trackWidth = constraints.maxWidth;
            final double markerLeft =
                ((trackWidth - markerSize) * fraction).clamp(
              0.0,
              (trackWidth - markerSize).clamp(0.0, double.infinity),
            );

            return SizedBox(
              height: markerSize,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned(
                    left: 0,
                    right: 0,
                    top: (markerSize - 8) / 2,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: trackColor,
                        borderRadius: AppRadii.radiusPill,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: (markerSize - 8) / 2,
                    child: Container(
                      width:
                          (markerLeft + markerSize / 2).clamp(0.0, trackWidth),
                      height: 8,
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: AppRadii.radiusPill,
                      ),
                    ),
                  ),
                  Positioned(
                    left: markerLeft,
                    top: 0,
                    child: Container(
                      width: markerSize,
                      height: markerSize,
                      decoration: BoxDecoration(
                        color: darkSurface ? AppColors.navy : AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: fillColor, width: 3),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        if (showLabels) ...<Widget>[
          AppSpacing.vGapXs,
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  CurrencyFormatter.compact(range.min, range.currency),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                  style: AppTypography.bodySmall.copyWith(color: labelColor),
                ),
              ),
              Expanded(
                child: Text(
                  CurrencyFormatter.compact(range.median, range.currency),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: medianLabelColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  CurrencyFormatter.compact(range.max, range.currency),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTypography.bodySmall.copyWith(color: labelColor),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
