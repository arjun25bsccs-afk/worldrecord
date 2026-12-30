import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/currency_formatter.dart';

/// Lightweight offline bar chart for salary trend series.
///
/// Pure Flutter layout (no third-party chart package, no network assets).
/// Highlights the most recent bar in solid teal, gives past bars a softer teal
/// tint, exposes per-bar values via tooltips, and scales axis labels so narrow
/// phones never overflow.
class TrendBarChart extends StatelessWidget {
  const TrendBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.currencyCode = 'INR',
    this.height = 168,
  }) : assert(values.length == labels.length, 'values and labels must align.');

  final List<double> values;
  final List<String> labels;
  final String currencyCode;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color pastBarColor = isDark
        ? AppColors.tealLight.withValues(alpha: 0.3)
        : AppColors.teal.withValues(alpha: 0.28);
    final Color currentBarColor =
        isDark ? AppColors.tealLight : AppColors.tealDark;

    final int count = values.length;
    final double maxValue = values.isEmpty
        ? 1
        : values.fold<double>(0, (double a, double b) => math.max(a, b));
    final double scaleMax = maxValue > 0 ? maxValue : 1;
    final double maxBarHeight = height - 8;

    Widget legendDot(Color color, String label) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppRadii.radiusXs,
            ),
          ),
          AppSpacing.hGapXxs,
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(color: bodyColor),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xxs,
          alignment: WrapAlignment.spaceBetween,
          children: <Widget>[
            legendDot(pastBarColor, 'Earlier periods'),
            legendDot(currentBarColor, 'Latest median'),
          ],
        ),
        AppSpacing.vGapSm,
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < count; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        Tooltip(
                          message:
                              '${labels[i]}: ${CurrencyFormatter.compact(values[i], currencyCode)}',
                          child: Container(
                            key: Key('trend-bar-$i'),
                            height: (maxBarHeight *
                                    (values[i] / scaleMax).clamp(0.04, 1.0))
                                .clamp(4.0, maxBarHeight),
                            decoration: BoxDecoration(
                              color: i == count - 1
                                  ? currentBarColor
                                  : pastBarColor,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        AppSpacing.vGapXxs,
        Divider(
          height: 1,
          thickness: 1,
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
        AppSpacing.vGapXs,
        Row(
          children: <Widget>[
            for (int i = 0; i < count; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      (count <= 6 || i % 3 == 0 || i == count - 1)
                          ? labels[i]
                          : '',
                      maxLines: 1,
                      softWrap: false,
                      style: AppTypography.labelSmall.copyWith(
                        color: i == count - 1 ? titleColor : bodyColor,
                        fontWeight:
                            i == count - 1 ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
