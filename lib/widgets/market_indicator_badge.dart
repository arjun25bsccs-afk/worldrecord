import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/salary_comparison.dart';

/// Canonical badge for the three salary comparison indicators:
/// `Below market`, `Market range` and `Above market`.
///
/// Uses an icon **plus** an explicit text label (never color alone) and the
/// navy / teal / white palette. Content is built with a [Wrap] so long labels
/// and percentage captions wrap cleanly on narrow phones instead of
/// overflowing.
class MarketIndicatorBadge extends StatelessWidget {
  const MarketIndicatorBadge({
    super.key,
    required this.indicator,
    this.caption,
    this.onDark = false,
    this.compact = false,
    this.alignment = Alignment.centerLeft,
  });

  final MarketSalaryIndicator indicator;

  /// Optional secondary text such as `'+9.1% vs median'`.
  final String? caption;

  /// Set true on navy hero surfaces or dark backgrounds.
  final bool onDark;

  final bool compact;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final bool darkSurface =
        onDark || Theme.of(context).brightness == Brightness.dark;

    final Color background;
    final Color borderColor;
    final Color foreground;
    final IconData icon;

    switch (indicator) {
      case MarketSalaryIndicator.belowMarket:
        background = darkSurface
            ? AppColors.darkSurfaceElevated
            : AppColors.surfaceMuted;
        borderColor = darkSurface
            ? AppColors.textSecondaryOnDark
            : AppColors.borderStrong;
        foreground = darkSurface ? AppColors.white : AppColors.navy;
        icon = Icons.south_rounded;
      case MarketSalaryIndicator.marketRange:
        background = AppColors.tealDark;
        borderColor = darkSurface ? AppColors.tealLight : AppColors.tealDark;
        foreground = AppColors.white;
        icon = Icons.check_circle_rounded;
      case MarketSalaryIndicator.aboveMarket:
        background = darkSurface ? AppColors.navyLight : AppColors.navy;
        borderColor = darkSurface ? AppColors.tealLight : AppColors.navy;
        foreground = AppColors.white;
        icon = Icons.north_rounded;
    }

    return Semantics(
      label: caption == null ? indicator.label : '${indicator.label}, $caption',
      child: Align(
        alignment: alignment,
        child: Container(
          padding: compact
              ? const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xxs,
                )
              : AppSpacing.chipPadding,
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadii.radiusPill,
            border: Border.all(color: borderColor),
          ),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: <Widget>[
              Icon(icon, size: compact ? 14 : 16, color: foreground),
              Text(
                indicator.label,
                softWrap: true,
                style: (compact
                        ? AppTypography.labelSmall
                        : AppTypography.labelMedium)
                    .copyWith(color: foreground),
              ),
              if (caption != null && caption!.isNotEmpty)
                Text(
                  caption!,
                  softWrap: true,
                  style: AppTypography.labelSmall.copyWith(
                    color: foreground,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
