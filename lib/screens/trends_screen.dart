import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../utils/salary_distribution.dart';
import '../widgets/widgets.dart';
import 'salary_distribution_screen.dart';

/// Trends tab: deterministic sample salary trend charts by role, location
/// and time horizon.
///
/// All series come from [MarketBenchmark.trendSeries] (offline sample data,
/// no external chart packages or network calls).
class TrendsScreen extends StatefulWidget {
  const TrendsScreen({
    super.key,
    this.scrollController,
    this.initialRole = sampleFlutterRole,
    this.initialLocation = sampleBengaluru,
    this.initialMonths = 12,
    this.onOpenSalaryDistribution,
  });

  final ScrollController? scrollController;
  final JobRole initialRole;
  final Location initialLocation;
  final int initialMonths;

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

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        controller: widget.scrollController,
        key: const Key('trends-scroll'),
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
                        setState(() => _locationId = value);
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

            // Cross-role comparison
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Annual median growth by role',
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    '12-month sample change in ${_location.city} ($currency)',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapMd,
                  for (int i = 0; i < sampleJobRoles.length; i++) ...<Widget>[
                    if (i > 0) AppSpacing.vGapSm,
                    Builder(
                      builder: (BuildContext context) {
                        final JobRole role = sampleJobRoles[i];
                        final double rate = MarketBenchmark.changePercent(
                          MarketBenchmark.trendSeries(
                            role: role,
                            location: _location,
                            months: 12,
                          ),
                        );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    role.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodyMedium.copyWith(
                                      color: titleColor,
                                    ),
                                  ),
                                ),
                                AppSpacing.hGapSm,
                                Text(
                                  '${rate >= 0 ? '+' : ''}${rate.toStringAsFixed(1)}%',
                                  style: AppTypography.titleSmall.copyWith(
                                    color: accentText,
                                  ),
                                ),
                              ],
                            ),
                            AppSpacing.vGapXxs,
                            ClipRRect(
                              borderRadius: AppRadii.radiusPill,
                              child: LinearProgressIndicator(
                                value: (rate / 15).clamp(0.05, 1.0),
                                minHeight: 6,
                                backgroundColor: isDark
                                    ? AppColors.darkSurfaceElevated
                                    : AppColors.surfaceMuted,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(accentText),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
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
}
