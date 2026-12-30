import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../utils/salary_distribution.dart';
import '../utils/salary_trends.dart';
import '../widgets/widgets.dart';
import 'salary_distribution_screen.dart';

/// Trends tab: deterministic sample salary trend charts by role, location
/// and time horizon, plus M14 salary-change comparisons across experience
/// levels, job roles and cities.
///
/// All series come from bundled sample data via [MarketBenchmark] and
/// `SalaryTrendData` (offline sample datasets, fixed offline FX conversion,
/// no external chart packages and no network calls).
class TrendsScreen extends StatefulWidget {
  const TrendsScreen({
    super.key,
    this.scrollController,
    this.initialRole = sampleFlutterRole,
    this.initialLocation = sampleBengaluru,
    this.initialMonths = 12,
    this.initialExperience = sampleMidExperience,
    this.initialDimension = SalaryTrendDimension.experience,
    this.initialCurrencyCode,
    this.onOpenSalaryDistribution,
  });

  final ScrollController? scrollController;
  final JobRole initialRole;
  final Location initialLocation;
  final int initialMonths;
  final ExperienceRange initialExperience;
  final SalaryTrendDimension initialDimension;
  final String? initialCurrencyCode;

  /// Optional hook for opening the M13 salary distribution explorer. Defaults
  /// to pushing `SalaryDistributionScreen` with the selected role and city.
  final VoidCallback? onOpenSalaryDistribution;

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  late String _roleId = widget.initialRole.id;
  late String _locationId = widget.initialLocation.id;
  late int _months = _normalizeMonths(widget.initialMonths);
  late int _experienceMinYears = widget.initialExperience.minYears;
  late SalaryTrendDimension _dimension = widget.initialDimension;
  late String _displayCurrency = widget.initialCurrencyCode?.toUpperCase() ??
      MarketBenchmark.currencyForLocation(widget.initialLocation);
  late bool _currencyManuallySet = widget.initialCurrencyCode != null;
  TrendLineValueMode _lineMode = TrendLineValueMode.level;
  String? _selectedGroupId;

  static int _normalizeMonths(int value) {
    if (value <= 6) return 6;
    if (value <= 12) return 12;
    return 36;
  }

  JobRole get _role => sampleJobRoles.firstWhere(
        (JobRole r) => r.id == _roleId,
        orElse: () => sampleJobRoles.first,
      );

  Location get _location => sampleLocations.firstWhere(
        (Location l) => l.id == _locationId,
        orElse: () => sampleLocations.first,
      );

  ExperienceRange get _experience => sampleExperienceRanges.firstWhere(
        (ExperienceRange e) => e.minYears == _experienceMinYears,
        orElse: () => sampleMidExperience,
      );

  SalaryTrendComparisonDataset get _trendDataset => SalaryTrendData.datasetFor(
        dimension: _dimension,
        role: _role,
        location: _location,
        experience: _experience,
        companySize: sampleLarge,
        months: _months,
        currencyCode: _displayCurrency,
      );

  void _openSalaryDistribution() {
    if (widget.onOpenSalaryDistribution != null) {
      widget.onOpenSalaryDistribution!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SalaryDistributionScreen(
          initialRole: _role,
          initialLocation: _location,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color accentText = isDark ? AppColors.tealLight : AppColors.tealDark;
    final Color lineColor = isDark ? AppColors.darkBorder : AppColors.border;

    final List<SalaryTrendPoint> points = MarketBenchmark.trendSeries(
      role: _role,
      location: _location,
      months: _months,
    );
    final double currentMedian = points.last.median;
    final String currency = MarketBenchmark.currencyForLocation(_location);
    final double growth = MarketBenchmark.changePercent(points);
    final double minPoint = points.fold<double>(
      double.infinity,
      (double a, SalaryTrendPoint p) => math.min(a, p.median),
    );
    final double maxPoint = points.fold<double>(
      0,
      (double a, SalaryTrendPoint p) => math.max(a, p.median),
    );
    final String periodLabel = MarketBenchmark.periodLabel(_months);
    final SalaryTrendComparisonDataset dataset = _trendDataset;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        controller: widget.scrollController,
        key: const Key('trends-scroll'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Salary trends',
              style: AppTypography.headlineSmall.copyWith(color: titleColor),
            ),
            AppSpacing.vGapXxs,
            Text(
              'Illustrative median pay movement by role, market and horizon.',
              style: AppTypography.bodyMedium.copyWith(color: bodyColor),
            ),
            AppSpacing.vGapMd,

            // Filters
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppDropdownField<String>(
                    key: const Key('trends-role-dropdown'),
                    label: 'Job role',
                    initialValue: _roleId,
                    options: <AppDropdownOption<String>>[
                      for (final JobRole role in sampleJobRoles)
                        AppDropdownOption<String>(
                          value: role.id,
                          label: role.title,
                        ),
                    ],
                    onChanged: (String? value) {
                      if (value != null) setState(() => _roleId = value);
                    },
                  ),
                  AppSpacing.vGapSm,
                  AppDropdownField<String>(
                    key: const Key('trends-location-dropdown'),
                    label: 'Location',
                    initialValue: _locationId,
                    options: <AppDropdownOption<String>>[
                      for (final Location location in sampleLocations)
                        AppDropdownOption<String>(
                          value: location.id,
                          label: location.city,
                        ),
                    ],
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() {
                          _locationId = value;
                          if (!_currencyManuallySet) {
                            _displayCurrency =
                                MarketBenchmark.currencyForLocation(_location);
                          }
                        });
                      }
                    },
                  ),
                  AppSpacing.vGapMd,
                  Text(
                    'Time horizon',
                    style: AppTypography.labelMedium.copyWith(
                      color: bodyColor,
                    ),
                  ),
                  AppSpacing.vGapXs,
                  KeyedSubtree(
                    key: const Key('trends-period-selector'),
                    child: SegmentedButton<int>(
                      key: const ValueKey<String>('trends-segmented-button'),
                      segments: const <ButtonSegment<int>>[
                        ButtonSegment<int>(value: 6, label: Text('6M')),
                        ButtonSegment<int>(value: 12, label: Text('1Y')),
                        ButtonSegment<int>(value: 36, label: Text('3Y')),
                      ],
                      selected: <int>{_months},
                      showSelectedIcon: false,
                      onSelectionChanged: (Set<int> selected) {
                        if (selected.isNotEmpty) {
                          setState(() => _months = selected.first);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,

            // Headline median + period change
            AppCard.hero(
              key: const Key('trends-summary-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Current sample median',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondaryOnDark,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      CurrencyFormatter.full(currentMedian, currency),
                      key: const Key('trends-current-median'),
                      maxLines: 1,
                      style: AppTypography.amountLarge.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    '${_role.title} · ${_location.city} · Annual $currency',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondaryOnDark,
                    ),
                  ),
                  AppSpacing.vGapMd,
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Container(
                        padding: AppSpacing.chipPadding,
                        decoration: BoxDecoration(
                          color: AppColors.tealLight.withValues(alpha: 0.16),
                          borderRadius: AppRadii.radiusPill,
                        ),
                        child: Text(
                          '${growth >= 0 ? '+' : ''}${growth.toStringAsFixed(1)}%',
                          key: const Key('trends-change-percent'),
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.tealLight,
                          ),
                        ),
                      ),
                      Text(
                        'over $periodLabel',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondaryOnDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,

            // Chart
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Median pay trajectory',
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    '${points.length} data points · Hover or long-press bars for values',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapMd,
                  TrendBarChart(
                    key: const Key('trends-bar-chart'),
                    values: <double>[
                      for (final SalaryTrendPoint p in points) p.median,
                    ],
                    labels: <String>[
                      for (final SalaryTrendPoint p in points) p.label,
                    ],
                    currencyCode: currency,
                  ),
                  AppSpacing.vGapMd,
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Low ${CurrencyFormatter.compact(minPoint, currency)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall.copyWith(
                            color: bodyColor,
                          ),
                        ),
                      ),
                      AppSpacing.hGapXs,
                      Expanded(
                        child: Text(
                          'High ${CurrencyFormatter.compact(maxPoint, currency)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: AppTypography.bodySmall.copyWith(
                            color: bodyColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.vGapLg,

            // Salary changes across groups (M14)
            Text(
              'Salary changes by group',
              key: const Key('trends-m14-heading'),
              style: AppTypography.titleLarge.copyWith(color: titleColor),
            ),
            AppSpacing.vGapXxs,
            Text(
              'Compare sample median pay changes across experience levels, '
              'job roles and cities using offline sample datasets.',
              style: AppTypography.bodySmall.copyWith(color: bodyColor),
            ),
            AppSpacing.vGapSm,

            AppCard(
              key: const Key('trends-m14-controls-card'),
              padding: AppSpacing.cardPaddingCompact,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Break down by',
                    style: AppTypography.labelMedium.copyWith(
                      color: bodyColor,
                    ),
                  ),
                  AppSpacing.vGapXs,
                  LayoutBuilder(
                    builder: (
                      BuildContext context,
                      BoxConstraints constraints,
                    ) {
                      return Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          for (final SalaryTrendDimension dim
                              in SalaryTrendDimension.values)
                            _buildPillButton(
                              key: Key('trends-dimension-${dim.name}'),
                              label: dim.label,
                              selected: _dimension == dim,
                              maxWidth: constraints.maxWidth,
                              accentText: accentText,
                              titleColor: titleColor,
                              lineColor: lineColor,
                              onTap: () => setState(() {
                                _dimension = dim;
                                _selectedGroupId = null;
                              }),
                            ),
                        ],
                      );
                    },
                  ),
                  if (_dimension !=
                      SalaryTrendDimension.experience) ...<Widget>[
                    AppSpacing.vGapSm,
                    KeyedSubtree(
                      key: const Key('trends-m14-experience-dropdown'),
                      child: AppDropdownField<int>(
                        key: ValueKey<String>(
                          'trends-m14-exp-$_experienceMinYears',
                        ),
                        label: 'Experience level',
                        initialValue: _experienceMinYears,
                        options: <AppDropdownOption<int>>[
                          for (final ExperienceRange exp
                              in sampleExperienceRanges)
                            AppDropdownOption<int>(
                              value: exp.minYears,
                              label: exp.displayName,
                            ),
                        ],
                        onChanged: (int? value) {
                          if (value != null) {
                            setState(() {
                              _experienceMinYears = value;
                              _selectedGroupId = null;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                  AppSpacing.vGapSm,
                  KeyedSubtree(
                    key: const Key('trends-currency-dropdown'),
                    child: AppDropdownField<String>(
                      key: ValueKey<String>(
                        'trends-currency-$_displayCurrency',
                      ),
                      label: 'Display currency',
                      initialValue: _displayCurrency,
                      options: <AppDropdownOption<String>>[
                        for (final String code
                            in MarketBenchmark.supportedCurrencies)
                          AppDropdownOption<String>(
                            value: code,
                            label: code,
                          ),
                      ],
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() {
                            _displayCurrency = value;
                            _currencyManuallySet = true;
                          });
                        }
                      },
                    ),
                  ),
                  if (dataset.hasMixedCurrencies) ...<Widget>[
                    AppSpacing.vGapXs,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.currency_exchange,
                          size: 16,
                          color: accentText,
                        ),
                        AppSpacing.hGapXs,
                        Expanded(
                          child: Text(
                            'Native market pay converted with fixed offline '
                            'rates (${MarketBenchmark.fxSummary}).',
                            key: const Key('trends-fx-note'),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              color: bodyColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            AppSpacing.vGapMd,

            // Multi-series line comparison
            AppCard(
              key: const Key('trends-trend-lines-card'),
              padding: AppSpacing.cardPaddingCompact,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    dataset.dimension.chartTitle,
                    key: const Key('trends-trend-lines-title'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    _lineContextCaption(dataset, periodLabel),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapSm,
                  LayoutBuilder(
                    builder: (
                      BuildContext context,
                      BoxConstraints constraints,
                    ) {
                      return Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          for (final TrendLineValueMode mode
                              in TrendLineValueMode.values)
                            _buildPillButton(
                              key: Key('trends-line-mode-${mode.name}'),
                              label: mode.label,
                              selected: _lineMode == mode,
                              maxWidth: constraints.maxWidth,
                              accentText: accentText,
                              titleColor: titleColor,
                              lineColor: lineColor,
                              onTap: () => setState(() => _lineMode = mode),
                            ),
                        ],
                      );
                    },
                  ),
                  AppSpacing.vGapSm,
                  SalaryTrendLineChart(
                    key: const Key('trends-salary-trend-line-chart'),
                    series: dataset.groups,
                    mode: _lineMode,
                    currencyCode: dataset.currency,
                    height: 210,
                    highlightedSeriesId: _effectiveSelectedId(dataset),
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,

            // Period change bars
            AppCard(
              key: const Key('trends-change-bars-card'),
              padding: AppSpacing.cardPaddingCompact,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Period change by ${dataset.dimension.shortLabel.toLowerCase()}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    'Start-to-end median change over $periodLabel '
                    'in ${dataset.currency}. Tap a group to highlight it above.',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapMd,
                  SalaryChangeBarChart(
                    key: const Key('trends-salary-change-bar-chart'),
                    groups: dataset.groups,
                    currencyCode: dataset.currency,
                    selectedGroupId: _effectiveSelectedId(dataset),
                    onGroupSelected: (SalaryTrendSeries group) {
                      setState(() => _selectedGroupId = group.id);
                    },
                  ),
                  AppSpacing.vGapMd,
                  _buildInsightsStrip(
                      dataset, titleColor, bodyColor, lineColor),
                ],
              ),
            ),
            AppSpacing.vGapLg,

            // Salary distribution (M13) — minimum, average & maximum ranges
            AppCard(
              key: const Key('trends-salary-distribution-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Salary distribution',
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    'Minimum, average and maximum ranges for ${_role.title} '
                    'in ${_location.city} by experience level ($currency).',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapMd,
                  SalaryDistributionBarChart(
                    key: const Key('trends-salary-distribution-chart'),
                    points: SalaryDistributionData.datasetFor(
                      dimension: SalaryDistributionDimension.experience,
                      role: _role,
                      location: _location,
                      experience: sampleMidExperience,
                      companySize: sampleLarge,
                    ).points,
                    currencyCode: currency,
                    height: 190,
                  ),
                  AppSpacing.vGapMd,
                  AppButton.outlined(
                    key: const Key('trends-salary-distribution-button'),
                    label: 'Explore salary distribution',
                    isExpanded: true,
                    onPressed: _openSalaryDistribution,
                  ),
                ],
              ),
            ),
            AppSpacing.vGapLg,

            Text(
              'Negotiation timing',
              style: AppTypography.titleLarge.copyWith(color: titleColor),
            ),
            AppSpacing.vGapSm,
            const NegotiationTipCard(tip: sampleTimingTip),
            AppSpacing.vGapMd,
          ],
        ),
      ),
    );
  }

  String? _effectiveSelectedId(SalaryTrendComparisonDataset dataset) {
    final String? id = _selectedGroupId;
    if (id == null) return null;
    for (final SalaryTrendSeries g in dataset.groups) {
      if (g.id == id) return id;
    }
    return null;
  }

  String _lineContextCaption(
    SalaryTrendComparisonDataset dataset,
    String periodLabel,
  ) {
    switch (_dimension) {
      case SalaryTrendDimension.experience:
        return '${_role.title} · ${_location.city} · $periodLabel';
      case SalaryTrendDimension.role:
        return '${_location.city} · ${_experience.displayName} · $periodLabel';
      case SalaryTrendDimension.city:
        return '${_role.title} · ${_experience.displayName} · $periodLabel';
    }
  }

  Widget _buildPillButton({
    required Key key,
    required String label,
    required bool selected,
    required double maxWidth,
    required Color accentText,
    required Color titleColor,
    required Color lineColor,
    required VoidCallback onTap,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        key: key,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? (isDark
                      ? AppColors.tealLight.withValues(alpha: 0.16)
                      : AppColors.tealSoft)
                  : (isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.surfaceSubtle),
              borderRadius: AppRadii.radiusPill,
              border: Border.all(
                color: selected ? accentText : lineColor,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelMedium.copyWith(
                color: selected ? accentText : titleColor,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInsightsStrip(
    SalaryTrendComparisonDataset dataset,
    Color titleColor,
    Color bodyColor,
    Color lineColor,
  ) {
    final SalaryTrendSeries? fastest = dataset.fastestGrowing;
    final SalaryTrendSeries? slowest = dataset.slowestGrowing;
    return Container(
      key: const Key('trends-trend-insights-card'),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkSurfaceElevated
            : AppColors.surfaceSubtle,
        borderRadius: AppRadii.radiusSm,
        border: Border.all(color: lineColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _insightRow(
            'Fastest growth',
            fastest == null
                ? '—'
                : '${fastest.label} (${SalaryTrendFormat.percent(fastest.changePercent)})',
            const Key('trends-fastest-group'),
            bodyColor,
            titleColor,
          ),
          AppSpacing.vGapXxs,
          _insightRow(
            'Slowest growth',
            slowest == null
                ? '—'
                : '${slowest.label} (${SalaryTrendFormat.percent(slowest.changePercent)})',
            const Key('trends-slowest-group'),
            bodyColor,
            titleColor,
          ),
          AppSpacing.vGapXxs,
          _insightRow(
            'Average change',
            SalaryTrendFormat.percent(dataset.averageChangePercent),
            const Key('trends-average-change'),
            bodyColor,
            titleColor,
          ),
        ],
      ),
    );
  }

  Widget _insightRow(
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: AppTypography.labelMedium.copyWith(color: titleColor),
          ),
        ),
      ],
    );
  }
}
