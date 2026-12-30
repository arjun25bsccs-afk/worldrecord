import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../utils/salary_trends.dart';

/// Reusable multi-series salary trend line chart (M14).
///
/// Compares how median pay changes over time across several groups at once
/// (experience levels, job roles or cities). Pure Flutter components
/// (`CustomPaint` lines/grid, widget chrome, `FittedBox` labels, `Tooltip` and
/// `Semantics`) — no third-party chart packages and no network assets.
///
/// Features:
/// - [TrendLineValueMode.level] shows salary levels on a shared currency axis;
///   [TrendLineValueMode.percentChange] normalizes every group to `%` change
///   from its first point so groups with different pay bases compare fairly.
/// - Tappable legend chips toggle series visibility (at least one stays on),
///   with a `Show all` action when any series is hidden.
/// - Tappable plot columns and x-axis labels select a period and update a
///   readable detail strip (`onPeriodSelected` also notifies the parent).
/// - Supports `onDark` (navy cards / dark theme), optional external series
///   highlight ([highlightedSeriesId]) and an explicit empty state.
class SalaryTrendLineChart extends StatefulWidget {
  const SalaryTrendLineChart({
    super.key,
    required this.series,
    this.mode = TrendLineValueMode.level,
    this.currencyCode,
    this.height = 210,
    this.onDark = false,
    this.initialSelectedIndex,
    this.selectedIndex,
    this.onPeriodSelected,
    this.highlightedSeriesId,
    this.showLegend = true,
    this.showDetail = true,
  });

  final List<SalaryTrendSeries> series;
  final TrendLineValueMode mode;

  /// Currency used for axis/value labels. Defaults to the first non-empty
  /// series' [SalaryTrendSeries.currency].
  final String? currencyCode;

  final double height;
  final bool onDark;

  final int? initialSelectedIndex;
  final int? selectedIndex;
  final ValueChanged<int>? onPeriodSelected;

  /// Optional series id emphasized across the plot (e.g. synced from a bar
  /// chart selection). Non-highlighted lines are slightly muted.
  final String? highlightedSeriesId;

  final bool showLegend;
  final bool showDetail;

  static const double axisGutterWidth = 46;
  static const double axisGap = 6;

  /// Palette-consistent series color (navy / teal / white family only).
  static Color seriesColor(int index, bool darkSurface) {
    switch (index % 4) {
      case 0:
        return darkSurface ? AppColors.tealLight : AppColors.teal;
      case 1:
        return darkSurface ? AppColors.white : AppColors.navy;
      case 2:
        return darkSurface ? AppColors.teal : AppColors.navyLight;
      default:
        return darkSurface
            ? AppColors.textSecondaryOnDark
            : AppColors.navyMuted;
    }
  }

  /// Dash pattern per series slot (`null` = solid line).
  static List<double>? dashFor(int index) {
    switch (index % 4) {
      case 0:
      case 1:
        return null;
      case 2:
        return const <double>[6, 4];
      default:
        return const <double>[2.5, 3.5];
    }
  }

  @override
  State<SalaryTrendLineChart> createState() => _SalaryTrendLineChartState();
}

class _SalaryTrendLineChartState extends State<SalaryTrendLineChart> {
  final Set<String> _hiddenIds = <String>{};
  late int _internalSelectedIndex = widget.initialSelectedIndex ?? -1;

  String get _currency {
    if (widget.currencyCode != null) return widget.currencyCode!;
    for (final SalaryTrendSeries s in widget.series) {
      if (!s.isEmpty) return s.currency;
    }
    return 'INR';
  }

  List<SalaryTrendSeries> get _plottable => <SalaryTrendSeries>[
        for (final SalaryTrendSeries s in widget.series)
          if (!s.isEmpty) s,
      ];

  List<SalaryTrendSeries> get _visible => <SalaryTrendSeries>[
        for (final SalaryTrendSeries s in _plottable)
          if (!_hiddenIds.contains(s.id)) s,
      ];

  bool get _percentMode => widget.mode == TrendLineValueMode.percentChange;

  int get _count {
    int maxCount = 0;
    for (final SalaryTrendSeries s in _plottable) {
      maxCount = math.max(maxCount, s.pointCount);
    }
    return maxCount;
  }

  List<String> get _labels {
    for (final SalaryTrendSeries s in _plottable) {
      if (s.pointCount == _count) {
        return <String>[for (final SalaryTrendPoint p in s.points) p.label];
      }
    }
    return <String>[for (int i = 0; i < _count; i++) '${i + 1}'];
  }

  int get _selectedIndex {
    final int count = _count;
    if (count == 0) return 0;
    final int raw = widget.selectedIndex ??
        (_internalSelectedIndex >= 0 ? _internalSelectedIndex : count - 1);
    return raw.clamp(0, count - 1);
  }

  void _selectIndex(int index) {
    final int safe = index.clamp(0, _count - 1);
    if (widget.selectedIndex == null && _internalSelectedIndex != safe) {
      setState(() => _internalSelectedIndex = safe);
    } else if (widget.selectedIndex != null) {
      setState(() {});
    }
    widget.onPeriodSelected?.call(safe);
  }

  void _toggleSeries(String id) {
    setState(() {
      if (_hiddenIds.contains(id)) {
        _hiddenIds.remove(id);
      } else if (_visible.length > 1) {
        _hiddenIds.add(id);
      }
    });
  }

  void _showAll() {
    setState(() => _hiddenIds.clear());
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

    final List<SalaryTrendSeries> plottable = _plottable;
    if (widget.series.isEmpty || plottable.isEmpty || _count == 0) {
      return Padding(
        key: const Key('trend-line-empty'),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Text(
          'No salary trend data available for this selection.',
          style: AppTypography.bodySmall.copyWith(color: bodyColor),
        ),
      );
    }

    final List<SalaryTrendSeries> visible = _visible;
    final int selectedIndex = _selectedIndex;
    final List<String> labels = _labels;
    final TrendAxisRange axis =
        SalaryTrendData.axisRangeFor(groups: visible, mode: widget.mode);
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
              for (int i = 0; i < widget.series.length; i++)
                _buildLegendChip(
                  series: widget.series[i],
                  color: SalaryTrendLineChart.seriesColor(i, darkSurface),
                  enabled: !_hiddenIds.contains(widget.series[i].id) &&
                      !widget.series[i].isEmpty,
                  titleColor: titleColor,
                  lineColor: lineColor,
                ),
              if (_hiddenIds.isNotEmpty)
                TextButton(
                  key: const Key('trend-line-show-all'),
                  onPressed: _showAll,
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
                width: SalaryTrendLineChart.axisGutterWidth,
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double h = constraints.maxHeight;
                    final List<double> ticks = axis.ticks(5);
                    return Stack(
                      children: <Widget>[
                        for (final double tick in ticks)
                          Positioned(
                            left: 0,
                            right: 0,
                            top: _tickTop(tick, axis, h),
                            height: 16,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                _axisText(tick),
                                maxLines: 1,
                                softWrap: false,
                                style: AppTypography.labelSmall.copyWith(
                                  color: bodyColor,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: SalaryTrendLineChart.axisGap),
              Expanded(
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: CustomPaint(
                        painter: SalaryTrendLinesPainter(
                          series: visible,
                          allSeries: widget.series,
                          axis: axis,
                          mode: widget.mode,
                          selectedIndex: selectedIndex,
                          highlightedSeriesId: widget.highlightedSeriesId,
                          darkSurface: darkSurface,
                          lineColor: lineColor,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int i = 0; i < _count; i++)
                            Expanded(
                              child: Semantics(
                                button: true,
                                selected: i == selectedIndex,
                                label: _columnSemantics(i, visible, labels),
                                child: GestureDetector(
                                  key: Key('trend-line-column-$i'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _selectIndex(i),
                                  child: Tooltip(
                                    message: _columnTooltip(i, visible, labels),
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        AppSpacing.vGapXxs,
        Row(
          children: <Widget>[
            const SizedBox(
              width: SalaryTrendLineChart.axisGutterWidth +
                  SalaryTrendLineChart.axisGap,
            ),
            Expanded(
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < _count; i++)
                    Expanded(
                      child: GestureDetector(
                        key: Key('trend-line-label-$i'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _selectIndex(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 1,
                            vertical: AppSpacing.xxs,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _showLabelAt(i) ? labels[i] : '',
                              maxLines: 1,
                              softWrap: false,
                              style: AppTypography.labelSmall.copyWith(
                                color:
                                    i == selectedIndex ? titleColor : bodyColor,
                                fontWeight: i == selectedIndex
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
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
        if (widget.showDetail) ...<Widget>[
          AppSpacing.vGapXs,
          _buildDetailStrip(
            selectedIndex: selectedIndex,
            labels: labels,
            visible: visible,
            darkSurface: darkSurface,
            titleColor: titleColor,
            bodyColor: bodyColor,
            lineColor: lineColor,
          ),
        ],
      ],
    );
  }

  double _tickTop(double tickValue, TrendAxisRange axis, double height) {
    const double topInset = SalaryTrendLinesPainter.topInset;
    const double bottomInset = SalaryTrendLinesPainter.bottomInset;
    final double usable = math.max(1.0, height - topInset - bottomInset);
    final double y = topInset + (1 - axis.fraction(tickValue)) * usable;
    return (y - 8).clamp(0.0, math.max(0.0, height - 16));
  }

  String _axisText(double value) => _percentMode
      ? SalaryTrendFormat.percentAxisTick(value)
      : CurrencyFormatter.compact(value, _currency);

  bool _showLabelAt(int i) {
    final int count = _count;
    if (count <= 6 || i == 0 || i == count - 1 || i == _selectedIndex) {
      return true;
    }
    if (count <= 12) return i % 2 == 0;
    return i % 3 == 0;
  }

  String _valueTextAt(SalaryTrendSeries s, int index) {
    if (_percentMode) {
      return SalaryTrendFormat.percent(s.percentChangeAt(index));
    }
    return CurrencyFormatter.compact(s.valueAt(index), s.currency);
  }

  String _columnTooltip(
    int index,
    List<SalaryTrendSeries> visible,
    List<String> labels,
  ) {
    final String period = labels[index];
    final String lines = <String>[
      for (final SalaryTrendSeries s in visible)
        if (index < s.pointCount)
          '${s.axisLabel}: ${_valueTextAt(s, index)}'
              '${_percentMode ? '' : ' (${SalaryTrendFormat.percent(s.percentChangeAt(index))})'}',
    ].join('\n');
    return '$period\n$lines';
  }

  String _columnSemantics(
    int index,
    List<SalaryTrendSeries> visible,
    List<String> labels,
  ) {
    return '${labels[index]}: '
        '${visible.map((SalaryTrendSeries s) => '${s.label} ${_valueTextAt(s, index)}').join(', ')}';
  }

  Widget _buildLegendChip({
    required SalaryTrendSeries series,
    required Color color,
    required bool enabled,
    required Color titleColor,
    required Color lineColor,
  }) {
    return Semantics(
      button: true,
      selected: enabled,
      label: '${series.label} series',
      child: GestureDetector(
        key: Key('trend-line-legend-${series.id}'),
        onTap: () => _toggleSeries(series.id),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xxs + 2,
          ),
          decoration: BoxDecoration(
            color: enabled ? null : Colors.transparent,
            borderRadius: AppRadii.radiusPill,
            border: Border.all(color: enabled ? color : lineColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 12,
                height: 4,
                decoration: BoxDecoration(
                  color: enabled ? color : color.withValues(alpha: 0.3),
                  borderRadius: AppRadii.radiusPill,
                ),
              ),
              AppSpacing.hGapXxs,
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  series.axisLabel,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: enabled
                        ? titleColor
                        : titleColor.withValues(alpha: 0.55),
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

  Color _colorForSeries(SalaryTrendSeries s, bool darkSurface) {
    final int index = widget.series.indexWhere(
      (SalaryTrendSeries item) => item.id == s.id,
    );
    return SalaryTrendLineChart.seriesColor(index < 0 ? 0 : index, darkSurface);
  }

  Widget _buildDetailStrip({
    required int selectedIndex,
    required List<String> labels,
    required List<SalaryTrendSeries> visible,
    required bool darkSurface,
    required Color titleColor,
    required Color bodyColor,
    required Color lineColor,
  }) {
    return Container(
      key: const Key('trend-line-detail'),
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
            labels[selectedIndex],
            key: const Key('trend-line-detail-period'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleSmall.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXs,
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final SalaryTrendSeries s in visible)
                Container(
                  key: Key('trend-line-detail-item-${s.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color:
                        darkSurface ? AppColors.darkSurface : AppColors.white,
                    borderRadius: AppRadii.radiusXs,
                    border: Border.all(
                      color: s.id == widget.highlightedSeriesId
                          ? _colorForSeries(s, darkSurface)
                          : lineColor,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _colorForSeries(s, darkSurface),
                          shape: BoxShape.circle,
                        ),
                      ),
                      AppSpacing.hGapXxs,
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 96),
                          child: Text(
                            s.axisLabel,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSmall.copyWith(
                              color: bodyColor,
                            ),
                          ),
                        ),
                      ),
                      AppSpacing.hGapXxs,
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _valueTextAt(s, selectedIndex),
                            key: Key('trend-line-detail-value-${s.id}'),
                            maxLines: 1,
                            softWrap: false,
                            style: AppTypography.labelMedium.copyWith(
                              color: titleColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Draws horizontal gridlines, selected-period guide, group lines and point
/// markers for [SalaryTrendLineChart].
class SalaryTrendLinesPainter extends CustomPainter {
  const SalaryTrendLinesPainter({
    required this.series,
    required this.allSeries,
    required this.axis,
    required this.mode,
    required this.selectedIndex,
    required this.highlightedSeriesId,
    required this.darkSurface,
    required this.lineColor,
  });

  static const double topInset = 12;
  static const double bottomInset = 12;

  final List<SalaryTrendSeries> series;
  final List<SalaryTrendSeries> allSeries;
  final TrendAxisRange axis;
  final TrendLineValueMode mode;
  final int selectedIndex;
  final String? highlightedSeriesId;
  final bool darkSurface;
  final Color lineColor;

  double yFor(double value, double height) {
    final double usable = math.max(1.0, height - topInset - bottomInset);
    return topInset + (1 - axis.fraction(value)) * usable;
  }

  double xFor(int index, int count, double width) {
    if (count <= 1) return width / 2;
    return (index + 0.5) * width / count;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final bool percentMode = mode == TrendLineValueMode.percentChange;

    final Paint gridPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.8)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (final double tick in axis.ticks(5)) {
      final double y = yFor(tick, size.height);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (percentMode && axis.min < 0 && axis.max > 0) {
      final double zeroY = yFor(0, size.height);
      final Paint zeroPaint = Paint()
        ..color = darkSurface
            ? AppColors.borderStrong.withValues(alpha: 0.65)
            : AppColors.borderStrong
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(0, zeroY), Offset(size.width, zeroY), zeroPaint);
    }

    final int count = series.fold<int>(
      0,
      (int m, SalaryTrendSeries s) => math.max(m, s.pointCount),
    );
    if (count == 0 || series.isEmpty) return;

    final int safeSelected = selectedIndex.clamp(0, count - 1);
    final double selectedX = xFor(safeSelected, count, size.width);

    final Paint guidePaint = Paint()
      ..color = (darkSurface ? AppColors.tealLight : AppColors.teal)
          .withValues(alpha: 0.45)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(selectedX, topInset),
      Offset(selectedX, size.height - bottomInset),
      guidePaint,
    );

    for (int i = 0; i < series.length; i++) {
      final SalaryTrendSeries s = series[i];
      if (s.pointCount < 1) continue;
      final int slot = allSeries.indexWhere(
        (SalaryTrendSeries item) => item.id == s.id,
      );
      final int safeSlot = slot < 0 ? i : slot;
      final bool emphasized =
          highlightedSeriesId != null && highlightedSeriesId == s.id;
      final double alpha =
          highlightedSeriesId == null || emphasized ? 1.0 : 0.35;
      final Color color =
          SalaryTrendLineChart.seriesColor(safeSlot, darkSurface)
              .withValues(alpha: alpha);

      final List<Offset> offsets = <Offset>[
        for (int j = 0; j < s.pointCount; j++)
          Offset(
            xFor(j, count, size.width),
            yFor(s.valueFor(j, mode), size.height),
          ),
      ];

      final Paint linePaint = Paint()
        ..color = color
        ..strokeWidth = emphasized ? 3.0 : 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (offsets.length == 1) {
        canvas.drawCircle(offsets.first, 4, Paint()..color = color);
      } else {
        final List<double>? dash = SalaryTrendLineChart.dashFor(safeSlot);
        if (dash == null) {
          final Path path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
          for (int j = 1; j < offsets.length; j++) {
            path.lineTo(offsets[j].dx, offsets[j].dy);
          }
          canvas.drawPath(path, linePaint);
        } else {
          for (int j = 0; j < offsets.length - 1; j++) {
            _drawDashedSegment(
              canvas,
              offsets[j],
              offsets[j + 1],
              linePaint,
              dash[0],
              dash[1],
            );
          }
        }
      }

      final Paint fillPaint = Paint()
        ..color = darkSurface ? AppColors.navy : AppColors.white
        ..style = PaintingStyle.fill;
      final Paint strokePaint = Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      for (int j = 0; j < offsets.length; j++) {
        final bool isSelected = j == safeSelected;
        final bool isEdge = j == 0 || j == offsets.length - 1;
        if (!isSelected && !isEdge) continue;
        final double r = isSelected ? 5.0 : 3.5;
        final Offset center = offsets[j];
        switch (safeSlot % 4) {
          case 0:
            canvas.drawCircle(center, r, fillPaint);
            canvas.drawCircle(center, r, strokePaint);
          case 1:
            final Rect rect = Rect.fromCenter(
              center: center,
              width: r * 2,
              height: r * 2,
            );
            canvas.drawRect(rect, fillPaint);
            canvas.drawRect(rect, strokePaint);
          default:
            canvas.drawCircle(center, r, Paint()..color = color);
        }
        if (isSelected) {
          canvas.drawCircle(center, r + 3, strokePaint..strokeWidth = 1.4);
          strokePaint.strokeWidth = 2;
        }
      }
    }
  }

  void _drawDashedSegment(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
    double dashLength,
    double gapLength,
  ) {
    final double total = (end - start).distance;
    if (total <= 0.5) return;
    final Offset direction = (end - start) / total;
    double distance = 0;
    while (distance < total) {
      final double segEnd = math.min(distance + dashLength, total);
      canvas.drawLine(
        start + direction * distance,
        start + direction * segEnd,
        paint,
      );
      distance += dashLength + gapLength;
    }
  }

  @override
  bool shouldRepaint(covariant SalaryTrendLinesPainter oldDelegate) {
    return oldDelegate.series != series ||
        oldDelegate.allSeries != allSeries ||
        oldDelegate.axis.min != axis.min ||
        oldDelegate.axis.max != axis.max ||
        oldDelegate.mode != mode ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.highlightedSeriesId != highlightedSeriesId ||
        oldDelegate.darkSurface != darkSurface ||
        oldDelegate.lineColor != lineColor;
  }
}
