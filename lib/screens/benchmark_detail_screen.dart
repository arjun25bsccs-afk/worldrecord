import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/benchmark_form_validators.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../utils/salary_comparison.dart';
import '../widgets/widgets.dart';

/// Detailed benchmark screen (M18).
///
/// Presents a full breakdown of one selected benchmark segment:
/// 1. Role information (title, family, level and description).
/// 2. Salary range (min / median / max and position bar).
/// 3. Comparison indicators (Below market · Market range · Above market,
///    plus pay used, difference vs median and estimated percentile).
/// 4. Experience details (experience band, company size, location).
/// 5. Related insights (sample size, confidence, spread, growth and FX).
///
/// Offline-first: all figures come from `sample_data.dart` and deterministic
/// [MarketBenchmark] ranges with fixed offline FX. Pay defaults to the
/// segment's sample median when [initialPay] is omitted or invalid.
///
/// Pass [embedded] as true to render only the scrollable body inside an
/// existing shell `Scaffold`; otherwise renders its own `Scaffold` and
/// [AppTopBar]. This screen is never a sixth bottom-nav destination.
class BenchmarkDetailScreen extends StatelessWidget {
  const BenchmarkDetailScreen({
    super.key,
    this.scrollController,
    this.embedded = false,
    this.initialRole = sampleFlutterRole,
    this.initialLocation = sampleBengaluru,
    this.initialExperience = sampleMidExperience,
    this.initialCompanySize = sampleLarge,
    this.initialPay,
  });

  final ScrollController? scrollController;

  /// When true, omits the outer `Scaffold` and `AppTopBar` for embedding
  /// inside an existing shell scaffold.
  final bool embedded;

  final JobRole initialRole;
  final Location initialLocation;
  final ExperienceRange initialExperience;
  final CompanySize initialCompanySize;

  /// Optional annual pay. Invalid or omitted values default to the
  /// segment's sample median.
  final double? initialPay;

  JobRole get _role => sampleJobRoles.firstWhere(
        (JobRole r) => r.id == initialRole.id,
        orElse: () => sampleJobRoles.first,
      );

  Location get _location => sampleLocations.firstWhere(
        (Location l) => l.id == initialLocation.id,
        orElse: () => sampleBengaluru,
      );

  ExperienceRange get _experience => sampleExperienceRanges.firstWhere(
        (ExperienceRange e) => e.minYears == initialExperience.minYears,
        orElse: () => sampleMidExperience,
      );

  CompanySize get _companySize => sampleCompanySizes.firstWhere(
        (CompanySize s) => s.id == initialCompanySize.id,
        orElse: () => sampleLarge,
      );

  SalaryRange get _range => MarketBenchmark.rangeFor(
        role: _role,
        location: _location,
        experience: _experience,
        companySize: _companySize,
      );

  double get _pay {
    final double? pay = initialPay;
    if (pay != null &&
        pay.isFinite &&
        pay > 0 &&
        pay < BenchmarkFormValidators.maxSalaryAmount) {
      return pay;
    }
    return _range.median;
  }

  BenchmarkResult get _result => MarketBenchmark.resultFor(
        role: _role,
        location: _location,
        experience: _experience,
        companySize: _companySize,
        pay: _pay,
      );

  @override
  Widget build(BuildContext context) {
    final Widget body = SafeArea(
      top: false,
      child: _buildBody(context),
    );
    if (embedded) return body;

    return Scaffold(
      appBar: const AppTopBar(
        title: 'Benchmark detail',
        subtitle: 'Role, range and comparison details',
      ),
      body: body,
    );
  }

  Widget _buildBody(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color accentText = isDark ? AppColors.tealLight : AppColors.tealDark;

    return SingleChildScrollView(
      controller: scrollController,
      key: const Key('benchmark-detail-scroll'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildRoleInformationCard(titleColor: titleColor),
          AppSpacing.vGapMd,
          _buildSalaryRangeCard(
            titleColor: titleColor,
            bodyColor: bodyColor,
          ),
          AppSpacing.vGapMd,
          _buildComparisonIndicatorsCard(
            titleColor: titleColor,
            bodyColor: bodyColor,
            accentText: accentText,
            isDark: isDark,
          ),
          AppSpacing.vGapMd,
          _buildExperienceDetailsCard(
            titleColor: titleColor,
            bodyColor: bodyColor,
          ),
          AppSpacing.vGapMd,
          _buildRelatedInsightsCard(
            titleColor: titleColor,
            bodyColor: bodyColor,
          ),
          AppSpacing.vGapMd,
        ],
      ),
    );
  }

  Widget _buildRoleInformationCard({required Color titleColor}) {
    final JobRole role = _role;
    return AppCard.hero(
      key: const Key('benchmark-detail-role-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              _HeroBadge(
                  label: role.level.isNotEmpty ? role.level : role.family),
              _HeroBadge(label: _result.position.label),
              _HeroBadge(
                label: '${_result.confidence.toUpperCase()} confidence',
              ),
            ],
          ),
          AppSpacing.vGapMd,
          Text(
            'Role information',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondaryOnDark,
            ),
          ),
          AppSpacing.vGapXxs,
          Text(
            role.title,
            key: const Key('benchmark-detail-role-title'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.headlineSmall.copyWith(color: AppColors.white),
          ),
          AppSpacing.vGapXxs,
          Text(
            '${role.family} · ${role.level}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondaryOnDark,
            ),
          ),
          if (role.description.isNotEmpty) ...<Widget>[
            AppSpacing.vGapSm,
            Text(
              role.description,
              key: const Key('benchmark-detail-role-description'),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondaryOnDark,
              ),
            ),
          ],
          AppSpacing.vGapSm,
          Text(
            '${_location.city} · ${_experience.displayName} · '
            '${_companySize.displayName}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.tealLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalaryRangeCard({
    required Color titleColor,
    required Color bodyColor,
  }) {
    final SalaryRange range = _range;
    final String currency = range.currency;
    return AppCard(
      key: const Key('benchmark-detail-range-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Salary range',
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXs,
          Text(
            'Estimated market median',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.full(range.median, currency),
              key: const Key('benchmark-detail-median-amount'),
              maxLines: 1,
              style: AppTypography.amountMedium.copyWith(color: titleColor),
            ),
          ),
          AppSpacing.vGapSm,
          _KeyValueLine(
            key: const Key('benchmark-detail-range-min'),
            label: 'Minimum',
            value: CurrencyFormatter.full(range.min, currency),
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapXs,
          _KeyValueLine(
            key: const Key('benchmark-detail-range-median'),
            label: 'Median',
            value: CurrencyFormatter.full(range.median, currency),
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapXs,
          _KeyValueLine(
            key: const Key('benchmark-detail-range-max'),
            label: 'Maximum',
            value: CurrencyFormatter.full(range.max, currency),
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapLg,
          SalaryRangeBar(
            key: const Key('benchmark-detail-range-bar'),
            range: range,
            markerValue: _pay,
          ),
          AppSpacing.vGapSm,
          Text(
            'Based on ${range.sampleSize} local sample records · '
            '${range.period.label} $currency',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonIndicatorsCard({
    required Color titleColor,
    required Color bodyColor,
    required Color accentText,
    required bool isDark,
  }) {
    final SalaryRange range = _range;
    final String currency = range.currency;
    final MarketSalaryIndicator active =
        MarketSalaryIndicator.fromSalary(_pay, range);
    final BenchmarkResult result = _result;
    final double diff = result.differenceFromMedian;
    final double diffPercent = result.differencePercent;
    final String diffSign = diff >= 0 ? '+' : '-';

    return AppCard(
      key: const Key('benchmark-detail-indicators-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Comparison indicators',
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXs,
          MarketIndicatorBadge(
            indicator: active,
            caption: SalaryComparisonData.describePosition(_pay, range),
          ),
          AppSpacing.vGapSm,
          for (int i = 0;
              i < MarketSalaryIndicator.values.length;
              i++) ...<Widget>[
            if (i > 0) AppSpacing.vGapSm,
            _IndicatorTile(
              indicator: MarketSalaryIndicator.values[i],
              range: range,
              isActive: MarketSalaryIndicator.values[i] == active,
              isDark: isDark,
              titleColor: titleColor,
              bodyColor: bodyColor,
              accentText: accentText,
            ),
          ],
          AppSpacing.vGapSm,
          Divider(
            height: AppSpacing.lg,
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
          _KeyValueLine(
            key: const Key('benchmark-detail-pay-used'),
            label: 'Pay used',
            value: CurrencyFormatter.full(_pay, currency),
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapXs,
          _KeyValueLine(
            key: const Key('benchmark-detail-vs-median'),
            label: 'Vs median',
            value: '$diffSign${CurrencyFormatter.full(diff.abs(), currency)} '
                '(${diffPercent >= 0 ? '+' : ''}${diffPercent.toStringAsFixed(1)}%)',
            valueColor: diff.abs() < 1 ? titleColor : accentText,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapXs,
          _KeyValueLine(
            key: const Key('benchmark-detail-estimated-rank'),
            label: 'Estimated rank',
            value: '${_ordinal(result.percentile.round())} percentile',
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceDetailsCard({
    required Color titleColor,
    required Color bodyColor,
  }) {
    return AppCard(
      key: const Key('benchmark-detail-experience-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Experience details',
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapSm,
          _KeyValueLine(
            key: const Key('benchmark-detail-experience'),
            label: 'Experience',
            value: _experience.displayName,
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapXs,
          _KeyValueLine(
            key: const Key('benchmark-detail-company-size'),
            label: 'Company size',
            value: _companySize.displayName,
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapXs,
          _KeyValueLine(
            key: const Key('benchmark-detail-location'),
            label: 'Location',
            value: _location.displayName,
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapXs,
          _KeyValueLine(
            label: 'Cost of living index',
            value: _location.costOfLivingIndex.toStringAsFixed(2),
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedInsightsCard({
    required Color titleColor,
    required Color bodyColor,
  }) {
    final SalaryRange range = _range;
    final BenchmarkResult result = _result;
    final double growth =
        MarketBenchmark.annualGrowthFor(role: _role, location: _location) * 100;

    return AppCard(
      key: const Key('benchmark-detail-insights-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Related insights',
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapSm,
          _KeyValueLine(
            label: 'Sample records',
            value: '${range.sampleSize} local records',
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapXs,
          _KeyValueLine(
            label: 'Confidence',
            value: result.confidence.toUpperCase(),
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapXs,
          _KeyValueLine(
            label: 'Range spread',
            value: CurrencyFormatter.full(range.spread, range.currency),
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapXs,
          _KeyValueLine(
            label: 'Sample annual growth',
            value: '${growth.toStringAsFixed(1)}%',
            valueColor: titleColor,
            labelColor: bodyColor,
          ),
          AppSpacing.vGapSm,
          Text(
            MarketBenchmark.fxSummary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
        ],
      ),
    );
  }

  static String _ordinal(int value) {
    final int mod100 = value % 100;
    if (mod100 >= 11 && mod100 <= 13) return '${value}th';
    switch (value % 10) {
      case 1:
        return '${value}st';
      case 2:
        return '${value}nd';
      case 3:
        return '${value}rd';
      default:
        return '${value}th';
    }
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.tealLight.withValues(alpha: 0.16),
        borderRadius: AppRadii.radiusPill,
        border: Border.all(
          color: AppColors.tealLight.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelSmall.copyWith(color: AppColors.tealLight),
      ),
    );
  }
}

class _IndicatorTile extends StatelessWidget {
  const _IndicatorTile({
    required this.indicator,
    required this.range,
    required this.isActive,
    required this.isDark,
    required this.titleColor,
    required this.bodyColor,
    required this.accentText,
  });

  final MarketSalaryIndicator indicator;
  final SalaryRange range;
  final bool isActive;
  final bool isDark;
  final Color titleColor;
  final Color bodyColor;
  final Color accentText;

  @override
  Widget build(BuildContext context) {
    final Color iconColor = isActive
        ? accentText
        : (isDark ? AppColors.textSecondaryOnDark : AppColors.navyMuted);
    final String boundLabel = switch (indicator) {
      MarketSalaryIndicator.belowMarket =>
        'Below ${CurrencyFormatter.compact(range.min, range.currency)}',
      MarketSalaryIndicator.marketRange =>
        '${CurrencyFormatter.compact(range.min, range.currency)} – '
            '${CurrencyFormatter.compact(range.max, range.currency)}',
      MarketSalaryIndicator.aboveMarket =>
        'Above ${CurrencyFormatter.compact(range.max, range.currency)}',
    };

    return AppCard(
      key: switch (indicator) {
        MarketSalaryIndicator.belowMarket =>
          const Key('benchmark-detail-indicator-below'),
        MarketSalaryIndicator.marketRange =>
          const Key('benchmark-detail-indicator-market'),
        MarketSalaryIndicator.aboveMarket =>
          const Key('benchmark-detail-indicator-above'),
      },
      variant: isActive ? AppCardVariant.accent : AppCardVariant.outlined,
      padding: AppSpacing.listItemPadding,
      semanticLabel: isActive
          ? '${indicator.label} indicator, active for this pay'
          : '${indicator.label} indicator',
      child: Row(
        children: <Widget>[
          Icon(SalaryComparisonBar.iconFor(indicator),
              size: 22, color: iconColor),
          AppSpacing.hGapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  indicator.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(
                    color: isActive ? accentText : titleColor,
                  ),
                ),
                AppSpacing.vGapXxs,
                Text(
                  '$boundLabel · ${indicator.tagline}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(color: bodyColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyValueLine extends StatelessWidget {
  const _KeyValueLine({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.labelColor,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          flex: 4,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMedium.copyWith(color: labelColor),
          ),
        ),
        AppSpacing.hGapSm,
        Expanded(
          flex: 6,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: AppTypography.titleSmall.copyWith(color: valueColor),
            ),
          ),
        ),
      ],
    );
  }
}
