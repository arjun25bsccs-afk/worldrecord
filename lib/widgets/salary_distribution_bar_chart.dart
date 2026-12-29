import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/salary_distribution.dart';

/// Reusable grouped column chart showing **Minimum**, **Average** and
/// **Maximum** salary ranges per category.
///
/// Pure Flutter chart components (`CustomPaint` gridlines, widget bars,
/// `FittedBox`-scaled axis labels, `Tooltip` and `Semantics`) — no third-party
/// chart package and no network assets, consistent with `TrendBarChart`.
///
/// Features:
/// - All three metrics visible by default in the navy/teal/white palette.
/// - Tappable legend chips toggle individual series (at least one stays on).
/// - Tappable groups highlight a category and update a readable detail strip
///   with exact figures (so narrow bars never need tiny inline labels).
class SalaryDistributionBarChart extends StatefulWidget {
  const SalaryDistributionBarChart({
    super.key,
    required this.points,
    this.currencyCode = 'INR',
    this.height = 216,
    this.onDark = false,
    this.initialSelectedId,
    this.selectedPointId,
    this.onPointSelected,
    this.showLegend = true,
  });

  final List<SalaryDistributionPoint> points;
  final String currencyCode;
  final double height;
  final bool onDark;

  final String? initialSelectedId;
  final String? selectedPointId;
  final ValueChanged<SalaryDistributionPoint>? onPointSelected;

  final bool showLegend;

  /// Static helper so painters and labels share identical series colors.
  static Color metricColor(SalaryDistributionMetric metric, bool darkSurface) {
    switch (metric) {
      case SalaryDistributionMetric.minimum:
        return darkSurface
            ? AppColors.textSecondaryOnDark
            : AppColors.navyMuted;
      case SalaryDistributionMetric.average:
        return darkSurface ? AppColors.tealLight : AppColors.teal;
      case SalaryDistributionMetric.maximum:
        return darkSurface ? AppColors.white : AppColors.navy;
    }
  }

  @override
  State<SalaryDistributionBarChart> createState() =>
      _SalaryDistributionBarChartState();
}

class _SalaryDistributionBarChartState
    extends State<SalaryDistributionBarChart> {
  static const double _axisGutterWidth = 38;
  static const double _axisGap = 6;

  late final Set<SalaryDistributionMetric> _visibleMetrics =
      <SalaryDistributionMetric>{...SalaryDistributionMetric.values};
  late String? _internalSelectedId =
      widget.initialSelectedId ?? widget.selectedPointId;

  List<SalaryDistributionMetric> get _orderedVisible =>
      <SalaryDistributionMetric>[
        for (final SalaryDistributionMetric m
            in SalaryDistributionMetric.values)
          if (_visibleMetrics.contains(m)) m,
      ];

  SalaryDistributionPoint? get _selectedPoint {
    if (widget.points.isEmpty) return null;
    final String? id = widget.selectedPointId ?? _internalSelectedId;
    if (id != null) {
      for (final SalaryDistributionPoint point in widget.points) {
        if (point.id == id) return point;
      }
    }
    return widget.points.first;
  }

  void _toggleMetric(SalaryDistributionMetric metric) {
    setState(() {
      if (_visibleMetrics.contains(metric)) {
        if (_visibleMetrics.length > 1) {
          _visibleMetrics.remove(metric);
        }
      } else {
        _visibleMetrics.add(metric);
      }
    });
  }

  void _showAllMetrics() {
    setState(() {
      _visibleMetrics
        ..clear()
        ..addAll(SalaryDistributionMetric.values);
    });
  }

  void _selectPoint(SalaryDistributionPoint point) {
    if (_internalSelectedId != point.id) {
      setState(() => _internalSelectedId = point.id);
    }
    widget.onPointSelected?.call(point);
  }

  @override
  Widget build(BuildContext context) {
    final bool darkSurface =
        widget.onDark || Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = darkSurface ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        darkSurface ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color lineColor =
        darkSurface ? AppColors.darkBorder : AppColors.border;
    final Color baselineColor =
        darkSurface ? AppColors.borderStrong : AppColors.borderStrong;

    if (widget.points.isEmpty) {
      return Padding(
        key: const Key('salary-dist-empty'),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Text(
          'No salary distribution data available for this selection.',
          style: AppTypography.bodySmall.copyWith(color: bodyColor),
        ),
      );
    }

    final double axisMax = SalaryDistributionScale.niceAxisMax(
      widget.points
          .map((SalaryDistributionPoint p) => p.max)
          .fold<double>(0, (double a, double b) => a > b ? a : b),
    );
    final SalaryDistributionPoint? selected = _selectedPoint;
    final List<SalaryDistributionMetric> visibleMetrics = _orderedVisible;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.showLegend) ...<Widget>[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              for (final SalaryDistributionMetric metric
                  in SalaryDistributionMetric.values)
                _buildLegendChip(metric, darkSurface, titleColor, lineColor),
              if (_visibleMetrics.length <
                  SalaryDistributionMetric.values.length)
                TextButton(
                  key: const Key('salary-dist-show-all'),
                  onPressed: _showAllMetrics,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 32),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Show all',
                    style: AppTypography.labelSmall.copyWith(
                      color: darkSurface
                          ? AppColors.tealLight
                          : AppColors.tealDark,
                    ),
                  ),
                ),
            ],
          ),
          AppSpacing.vGapSm,
        ],
        SizedBox(
          height: widget.height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: _axisGutterWidth,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    _axisTick(axisMax, bodyColor),
                    _axisTick(axisMax / 2, bodyColor),
                    _axisTick(0, bodyColor),
                  ],
                ),
              ),
              const SizedBox(width: _axisGap),
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double plotHeight = constraints.maxHeight;
                    return Stack(
                      children: <Widget>[
                        Positioned.fill(
                          child: CustomPaint(
                            painter: SalaryDistributionGridPainter(
                              lineColor: lineColor,
                              baselineColor: baselineColor,
                            ),
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (final SalaryDistributionPoint point
                                in widget.points)
                              Expanded(
                                child: _buildGroup(
                                  point: point,
                                  selectedId: selected?.id,
                                  axisMax: axisMax,
                                  plotHeight: plotHeight,
                                  darkSurface: darkSurface,
                                  visibleMetrics: visibleMetrics,
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        AppSpacing.vGapXxs,
        Row(
          children: <Widget>[
            const SizedBox(width: _axisGutterWidth + _axisGap),
            Expanded(
              child: Row(
                children: <Widget>[
                  for (final SalaryDistributionPoint point in widget.points)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxs),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            point.axisLabel,
                            maxLines: 1,
                            softWrap: false,
                            style: AppTypography.labelSmall.copyWith(
                              color: point.id == selected?.id
                                  ? titleColor
                                  : bodyColor,
                              fontWeight: point.id == selected?.id
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (selected != null) ...<Widget>[
          AppSpacing.vGapSm,
          _buildSelectedDetail(
            selected,
            darkSurface: darkSurface,
            titleColor: titleColor,
            bodyColor: bodyColor,
            lineColor: lineColor,
          ),
        ],
      ],
    );
  }

  Widget _axisTick(double value, Color color) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        CurrencyFormatter.compact(value, widget.currencyCode),
        maxLines: 1,
        softWrap: false,
        style: AppTypography.labelSmall.copyWith(color: color, fontSize: 10),
      ),
    );
  }

  Widget _buildLegendChip(
    SalaryDistributionMetric metric,
    bool darkSurface,
    Color titleColor,
    Color lineColor,
  ) {
    final bool enabled = _visibleMetrics.contains(metric);
    final Color dotColor =
        SalaryDistributionBarChart.metricColor(metric, darkSurface);
    return Semantics(
      button: true,
      selected: enabled,
      label: '${metric.label} series',
      child: GestureDetector(
        key: Key('salary-dist-legend-${metric.name}'),
        onTap: () => _toggleMetric(metric),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xxs + 2,
          ),
          decoration: BoxDecoration(
            color: enabled
                ? (darkSurface
                    ? AppColors.darkSurfaceElevated
                    : AppColors.surfaceSubtle)
                : Colors.transparent,
            borderRadius: AppRadii.radiusPill,
            border: Border.all(
              color: enabled ? dotColor : lineColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: enabled ? dotColor : dotColor.withValues(alpha: 0.3),
                  borderRadius: AppRadii.radiusXs,
                ),
              ),
              AppSpacing.hGapXxs,
              Flexible(
                child: Text(
                  metric.label,
                  maxLines: 2,
                  softWrap: true,
                  style: AppTypography.labelSmall.copyWith(
                    color: enabled
                        ? titleColor
                        : titleColor.withValues(alpha: 0.6),
                    fontWeight: enabled ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroup({
    required SalaryDistributionPoint point,
    required String? selectedId,
    required double axisMax,
    required double plotHeight,
    required bool darkSurface,
    required List<SalaryDistributionMetric> visibleMetrics,
  }) {
    final bool isSelected = point.id == selectedId;
    return Semantics(
      button: true,
      selected: isSelected,
      label: point.semanticSummaryIn(widget.currencyCode),
      child: GestureDetector(
        key: Key('salary-dist-group-${point.id}'),
        onTap: () => _selectPoint(point),
        behavior: HitTestBehavior.opaque,
        child: Tooltip(
          message: point.compactSummaryIn(widget.currencyCode),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: isSelected
                  ? (darkSurface
                      ? AppColors.tealLight.withValues(alpha: 0.10)
                      : AppColors.tealSoft.withValues(alpha: 0.7))
                  : Colors.transparent,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadii.sm),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final SalaryDistributionMetric metric in visibleMetrics)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(
                          key: Key(
                            'salary-dist-bar-${point.id}-${metric.name}',
                          ),
                          width: double.infinity,
                          height: _barHeight(
                            point.valueFor(metric),
                            axisMax,
                            plotHeight,
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: SalaryDistributionBarChart.metricColor(
                                metric,
                                darkSurface,
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double _barHeight(double value, double axisMax, double plotHeight) {
    if (value <= 0 || axisMax <= 0 || plotHeight <= 0) return 0;
    final double fraction = SalaryDistributionScale.fraction(value, axisMax);
    return (plotHeight * fraction.clamp(0.02, 1.0)).clamp(3.0, plotHeight);
  }

  Widget _buildSelectedDetail(
    SalaryDistributionPoint point, {
    required bool darkSurface,
    required Color titleColor,
    required Color bodyColor,
    required Color lineColor,
  }) {
    final String currency = widget.currencyCode;
    return Container(
      key: const Key('salary-dist-detail'),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: darkSurface
            ? AppColors.darkSurfaceElevated
            : AppColors.surfaceSubtle,
        borderRadius: AppRadii.radiusSm,
        border: Border.all(color: lineColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            point.label,
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleSmall.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXs,
          Row(
            children: <Widget>[
              for (int i = 0;
                  i < SalaryDistributionMetric.values.length;
                  i++) ...<Widget>[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          SalaryDistributionMetric.values[i].label,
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
                            point.valueFor(SalaryDistributionMetric.values[i]),
                            currency,
                          ),
                          key: Key(
                            'salary-dist-detail-value-'
                            '${SalaryDistributionMetric.values[i].name}',
                          ),
                          maxLines: 1,
                          softWrap: false,
                          style: AppTypography.amountSmall.copyWith(
                            color: titleColor,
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
  }
}

/// Horizontal reference gridlines and baseline painted behind chart bars.
class SalaryDistributionGridPainter extends CustomPainter {
  const SalaryDistributionGridPainter({
    required this.lineColor,
    required this.baselineColor,
  });

  final Color lineColor;
  final Color baselineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint gridPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;
    final Paint basePaint = Paint()
      ..color = baselineColor
      ..strokeWidth = 1.2;

    for (final double fraction in <double>[0.0, 0.5]) {
      final double y = (size.height * fraction).roundToDouble() + 0.5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final double baselineY = (size.height - 1).roundToDouble() - 0.5;
    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      basePaint,
    );
  }

  @override
  bool shouldRepaint(covariant SalaryDistributionGridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.baselineColor != baselineColor;
}
