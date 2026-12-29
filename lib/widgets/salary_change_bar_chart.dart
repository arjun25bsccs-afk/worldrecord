import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/salary_trends.dart';
import 'salary_trend_line_chart.dart';

/// Reusable horizontal change-bar chart comparing **period salary changes**
/// (`changeAmount` and `changePercent`) across groups (M14).
///
/// Each row shows a group's label, optional offline FX conversion badge
/// (`GBP → INR`), signed change percentage, magnitude bar, signed currency
/// delta and start → end median figures. Colors match `SalaryTrendLineChart`
/// series slots so both charts read as one coherent story.
///
/// Pure Flutter widgets with `Tooltip` and `Semantics`; 100% offline and free
/// of third-party chart packages. Supports light, dark and [onDark] surfaces,
/// controlled or uncontrolled selection, and an explicit empty state.
class SalaryChangeBarChart extends StatefulWidget {
  const SalaryChangeBarChart({
    super.key,
    required this.groups,
    this.currencyCode,
    this.onDark = false,
    this.initialSelectedId,
    this.selectedGroupId,
    this.onGroupSelected,
    this.showDetail = true,
    this.barHeight = 12,
  });

  final List<SalaryTrendSeries> groups;
  final String? currencyCode;
  final bool onDark;

  final String? initialSelectedId;
  final String? selectedGroupId;
  final ValueChanged<SalaryTrendSeries>? onGroupSelected;

  final bool showDetail;
  final double barHeight;

  @override
  State<SalaryChangeBarChart> createState() => _SalaryChangeBarChartState();
}

class _SalaryChangeBarChartState extends State<SalaryChangeBarChart> {
  late String? _internalSelectedId =
      widget.initialSelectedId ?? widget.selectedGroupId;

  SalaryTrendSeries? get _selected {
    if (widget.groups.isEmpty) return null;
    final String? id = widget.selectedGroupId ?? _internalSelectedId;
    if (id != null) {
      for (final SalaryTrendSeries g in widget.groups) {
        if (g.id == id) return g;
      }
    }
    return widget.groups.first;
  }

  void _select(SalaryTrendSeries group) {
    if (_internalSelectedId != group.id) {
      setState(() => _internalSelectedId = group.id);
    }
    widget.onGroupSelected?.call(group);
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
    final Color accentText =
        darkSurface ? AppColors.tealLight : AppColors.tealDark;

    if (widget.groups.isEmpty) {
      return Padding(
        key: const Key('trend-change-empty'),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Text(
          'No salary change data available for this selection.',
          style: AppTypography.bodySmall.copyWith(color: bodyColor),
        ),
      );
    }

    final double maxAbsChange = widget.groups.fold<double>(
      0,
      (double m, SalaryTrendSeries g) => math.max(m, g.changeAmount.abs()),
    );
    final SalaryTrendSeries? selected = _selected;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < widget.groups.length; i++) ...<Widget>[
          if (i > 0) AppSpacing.vGapXs,
          _buildRow(
            group: widget.groups[i],
            index: i,
            maxAbsChange: maxAbsChange,
            isSelected: widget.groups[i].id == selected?.id,
            darkSurface: darkSurface,
            titleColor: titleColor,
            bodyColor: bodyColor,
            lineColor: lineColor,
            accentText: accentText,
          ),
        ],
        if (widget.showDetail && selected != null) ...<Widget>[
          AppSpacing.vGapSm,
          _buildDetail(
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

  Widget _buildRow({
    required SalaryTrendSeries group,
    required int index,
    required double maxAbsChange,
    required bool isSelected,
    required bool darkSurface,
    required Color titleColor,
    required Color bodyColor,
    required Color lineColor,
    required Color accentText,
  }) {
    final String currency = widget.currencyCode ?? group.currency;
    final Color barColor = SalaryTrendLineChart.seriesColor(index, darkSurface);
    final double fraction = maxAbsChange > 0
        ? (group.changeAmount.abs() / maxAbsChange).clamp(0.03, 1.0)
        : (group.changeAmount == 0 ? 0.0 : 0.03);
    final Color pctColor =
        group.changePercent >= 0 ? accentText : AppColors.warning;

    return Semantics(
      button: true,
      selected: isSelected,
      label: group.semanticSummary,
      child: GestureDetector(
        key: Key('trend-change-row-${group.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _select(group),
        child: Tooltip(
          message: group.semanticSummary,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: isSelected
                  ? (darkSurface
                      ? AppColors.tealLight.withValues(alpha: 0.10)
                      : AppColors.tealSoft.withValues(alpha: 0.65))
                  : (darkSurface
                      ? AppColors.darkSurfaceElevated.withValues(alpha: 0.5)
                      : AppColors.surfaceSubtle),
              borderRadius: AppRadii.radiusSm,
              border: Border.all(
                color: isSelected ? barColor : lineColor,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        group.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleSmall.copyWith(
                          color: titleColor,
                        ),
                      ),
                    ),
                    if (group.wasConverted) ...<Widget>[
                      AppSpacing.hGapXs,
                      Container(
                        key: Key('trend-change-fx-${group.id}'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxs + 2,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: darkSurface
                              ? AppColors.darkSurfaceElevated
                              : AppColors.surfaceMuted,
                          borderRadius: AppRadii.radiusXs,
                        ),
                        child: Text(
                          '${group.nativeCurrency} → ${group.currency}',
                          maxLines: 1,
                          softWrap: false,
                          style: AppTypography.labelSmall.copyWith(
                            color: bodyColor,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                    AppSpacing.hGapXs,
                    Text(
                      SalaryTrendFormat.percent(group.changePercent),
                      key: Key('trend-change-pct-${group.id}'),
                      maxLines: 1,
                      softWrap: false,
                      style: AppTypography.labelMedium.copyWith(
                        color: pctColor,
                      ),
                    ),
                  ],
                ),
                AppSpacing.vGapXs,
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        height: widget.barHeight,
                        decoration: BoxDecoration(
                          color: darkSurface
                              ? AppColors.darkSurface
                              : AppColors.surfaceMuted,
                          borderRadius: AppRadii.radiusPill,
                        ),
                        child: LayoutBuilder(
                          builder: (
                            BuildContext context,
                            BoxConstraints constraints,
                          ) {
                            final double maxW = constraints.maxWidth;
                            final double fillW = fraction <= 0
                                ? 0.0
                                : (maxW * fraction).clamp(3.0, maxW);
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                key: Key('trend-change-bar-fill-${group.id}'),
                                width: fillW,
                                height: widget.barHeight,
                                decoration: BoxDecoration(
                                  color: barColor,
                                  borderRadius: AppRadii.radiusPill,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    AppSpacing.hGapSm,
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 104),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          SalaryTrendFormat.signedFullAmount(
                            group.changeAmount,
                            currency,
                          ),
                          key: Key('trend-change-amount-${group.id}'),
                          maxLines: 1,
                          softWrap: false,
                          style: AppTypography.amountSmall.copyWith(
                            color: titleColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                AppSpacing.vGapXxs,
                Text(
                  'Start ${CurrencyFormatter.compact(group.startMedian, currency)}'
                  ' → Now ${CurrencyFormatter.compact(group.endMedian, currency)}',
                  key: Key('trend-change-range-${group.id}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(color: bodyColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetail(
    SalaryTrendSeries group, {
    required bool darkSurface,
    required Color titleColor,
    required Color bodyColor,
    required Color lineColor,
  }) {
    final String currency = widget.currencyCode ?? group.currency;
    return Container(
      key: const Key('trend-change-detail'),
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
            group.label,
            key: const Key('trend-change-detail-title'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleSmall.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXs,
          _detailRow(
            'Start median',
            CurrencyFormatter.full(group.startMedian, currency),
            const Key('trend-change-detail-start'),
            bodyColor,
            titleColor,
          ),
          AppSpacing.vGapXxs,
          _detailRow(
            'Latest median',
            CurrencyFormatter.full(group.endMedian, currency),
            const Key('trend-change-detail-end'),
            bodyColor,
            titleColor,
          ),
          AppSpacing.vGapXxs,
          _detailRow(
            'Period change',
            '${SalaryTrendFormat.signedFullAmount(group.changeAmount, currency)} '
                '(${SalaryTrendFormat.percent(group.changePercent)})',
            const Key('trend-change-detail-change'),
            bodyColor,
            titleColor,
          ),
          if (group.wasConverted) ...<Widget>[
            AppSpacing.vGapXs,
            Text(
              'Converted from ${group.nativeCurrency} at fixed offline FX.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(color: bodyColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value,
    Key valueKey,
    Color bodyColor,
    Color titleColor,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          flex: 2,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
        ),
        AppSpacing.hGapXs,
        Expanded(
          flex: 3,
          child: Text(
            value,
            key: valueKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: AppTypography.labelMedium.copyWith(color: titleColor),
          ),
        ),
      ],
    );
  }
}
