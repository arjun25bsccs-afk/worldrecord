import 'package:material_ui/material_ui.dart';

import '../models/salary_range.dart';
import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/salary_comparison.dart';

/// Three-zone salary comparison track (Below market · Market range · Above
/// market) with a marker for the user's entered salary, a median tick and
/// explicit text labels for all three zones.
///
/// Complements `SalaryRangeBar` (which plots min–median–max on a single
/// gradient-free track) by splitting the axis into the three named comparison
/// bands from [MarketSalaryIndicator] and highlighting the user's current
/// band.
class SalaryComparisonBar extends StatelessWidget {
  const SalaryComparisonBar({
    super.key,
    required this.range,
    required this.markerValue,
    this.onDark = false,
    this.showLabels = true,
  });

  final SalaryRange range;
  final double markerValue;
  final bool onDark;
  final bool showLabels;

  static IconData iconFor(MarketSalaryIndicator indicator) {
    switch (indicator) {
      case MarketSalaryIndicator.belowMarket:
        return Icons.south_rounded;
      case MarketSalaryIndicator.marketRange:
        return Icons.check_circle_rounded;
      case MarketSalaryIndicator.aboveMarket:
        return Icons.north_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool darkSurface =
        onDark || Theme.of(context).brightness == Brightness.dark;
    final MarketSalaryIndicator active =
        MarketSalaryIndicator.fromSalary(markerValue, range);
    final double fraction = SalaryComparisonTrack.markerFraction(
      markerValue,
      range,
    );
    final double medianFraction = SalaryComparisonTrack.medianFraction(range);

    final Color trackBorder =
        darkSurface ? AppColors.darkBorder : AppColors.border;
    final Color medianTickColor = active == MarketSalaryIndicator.marketRange
        ? AppColors.white
        : (darkSurface ? AppColors.tealLight : AppColors.tealDark);
    final Color activeAccent = active == MarketSalaryIndicator.marketRange
        ? (darkSurface ? AppColors.tealLight : AppColors.tealDark)
        : (darkSurface ? AppColors.white : AppColors.navy);
    final Color labelColor =
        darkSurface ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color labelStrong = darkSurface ? AppColors.white : AppColors.navy;

    Color segmentColor(MarketSalaryIndicator band) {
      final bool isActive = band == active;
      switch (band) {
        case MarketSalaryIndicator.belowMarket:
          if (isActive) {
            return darkSurface ? AppColors.navyLight : AppColors.navyMuted;
          }
          return darkSurface
              ? AppColors.darkSurfaceElevated
              : AppColors.surfaceMuted;
        case MarketSalaryIndicator.marketRange:
          if (isActive) return AppColors.tealDark;
          return darkSurface ? AppColors.darkSurfaceHigh : AppColors.tealSoft;
        case MarketSalaryIndicator.aboveMarket:
          if (isActive) {
            return darkSurface ? AppColors.navyLight : AppColors.navy;
          }
          return darkSurface
              ? AppColors.darkSurfaceElevated
              : AppColors.surfacePressed;
      }
    }

    const double markerSize = 22;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double trackWidth = constraints.maxWidth;
            final double markerLeft = ((trackWidth - markerSize) * fraction)
                .clamp(
                    0.0, (trackWidth - markerSize).clamp(0.0, double.infinity));

            return SizedBox(
              height: markerSize + 8,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 7,
                    height: 16,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: AppRadii.radiusPill,
                        border: Border.all(color: trackBorder),
                      ),
                      child: ClipRRect(
                        borderRadius: AppRadii.radiusPill,
                        child: Row(
                          children: <Widget>[
                            for (int i = 0;
                                i < MarketSalaryIndicator.values.length;
                                i++) ...<Widget>[
                              if (i > 0)
                                Container(
                                  width: 2,
                                  color: trackBorder,
                                ),
                              Expanded(
                                child: ColoredBox(
                                  color: segmentColor(
                                    MarketSalaryIndicator.values[i],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Median reference tick inside the market-range segment.
                  Positioned(
                    left: ((trackWidth - 3) * medianFraction).clamp(
                      0.0,
                      (trackWidth - 3).clamp(0.0, double.infinity),
                    ),
                    top: 3,
                    child: Container(
                      width: 3,
                      height: 24,
                      decoration: BoxDecoration(
                        color: medianTickColor,
                        borderRadius: AppRadii.radiusXs,
                        border: Border.all(color: trackBorder, width: 0.5),
                      ),
                    ),
                  ),
                  // User salary marker.
                  Positioned(
                    left: markerLeft,
                    top: 4,
                    child: Container(
                      width: markerSize,
                      height: markerSize,
                      decoration: BoxDecoration(
                        color: darkSurface ? AppColors.navy : AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: activeAccent, width: 3.5),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: activeAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final MarketSalaryIndicator band
                  in MarketSalaryIndicator.values)
                Expanded(
                  child: Semantics(
                    selected: band == active,
                    label: band.label,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          iconFor(band),
                          size: 16,
                          color: band == active ? activeAccent : labelColor,
                        ),
                        AppSpacing.vGapXxs,
                        Text(
                          band.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSmall.copyWith(
                            color: band == active ? activeAccent : labelColor,
                            fontWeight: band == active
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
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
                    color: labelStrong,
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
