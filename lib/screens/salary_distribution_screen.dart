import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../utils/salary_distribution.dart';
import '../widgets/widgets.dart';
import 'salary_comparison_screen.dart';

/// Salary distribution screen (M13).
///
/// Presents reusable minimum / average / maximum salary range charts driven
/// entirely by bundled sample data (`sample_data.dart` and deterministic
/// `MarketBenchmark.rangeFor` slices) with fixed offline FX conversion when
/// comparing cities that use different currencies.
///
/// Two chart presentations are shown together so both reusable chart widgets
/// are demonstrated without extra navigation:
/// 1. [SalaryDistributionBarChart] — grouped columns for Minimum, Average and
///    Maximum per group (with tappable legend chips and selectable groups).
/// 2. [SalaryRangeDistributionChart] — horizontal min–max range bands with
///    average markers and an optional reference-salary guide.
///
/// Pass [embedded] as true to render only the scrollable body inside an
/// existing shell `Scaffold`; otherwise renders its own `Scaffold` with an
/// [AppTopBar]. This screen is never a sixth bottom-nav destination.
class SalaryDistributionScreen extends StatefulWidget {
  const SalaryDistributionScreen({
    super.key,
    this.scrollController,
    this.embedded = false,
    this.initialRole = sampleFlutterRole,
    this.initialLocation = sampleBengaluru,
    this.initialExperience = sampleMidExperience,
    this.initialCompanySize = sampleLarge,
    this.initialDimension = SalaryDistributionDimension.experience,
    this.initialReferenceSalary,
    this.onOpenSalaryComparison,
  });

  final ScrollController? scrollController;
  final bool embedded;

  final JobRole initialRole;
  final Location initialLocation;
  final ExperienceRange initialExperience;
  final CompanySize initialCompanySize;
  final SalaryDistributionDimension initialDimension;

  /// Optional initial salary overlay for the range-band chart. Defaults to
  /// the selected segment's average salary.
  final double? initialReferenceSalary;

  /// Hook for opening the M12 salary comparison screen with the selected
  /// segment's average salary. Defaults to pushing [SalaryComparisonScreen].
  final VoidCallback? onOpenSalaryComparison;

  @override
  State<SalaryDistributionScreen> createState() =>
      _SalaryDistributionScreenState();
}

class _SalaryDistributionScreenState extends State<SalaryDistributionScreen> {
  late String _roleId;
  late String _locationId;
  late int _experienceMinYears;
  late String _sizeId;
  late SalaryDistributionDimension _dimension;
  String? _focusedGroupId;

  @override
  void initState() {
    super.initState();
    _roleId = sampleJobRoles.any((JobRole r) => r.id == widget.initialRole.id)
        ? widget.initialRole.id
        : sampleJobRoles.first.id;
    _locationId =
        sampleLocations.any((Location l) => l.id == widget.initialLocation.id)
            ? widget.initialLocation.id
            : sampleLocations.first.id;
    _experienceMinYears = sampleExperienceRanges.any(
      (ExperienceRange e) => e.minYears == widget.initialExperience.minYears,
    )
        ? widget.initialExperience.minYears
        : sampleMidExperience.minYears;
    _sizeId = sampleCompanySizes.any(
      (CompanySize s) => s.id == widget.initialCompanySize.id,
    )
        ? widget.initialCompanySize.id
        : sampleLarge.id;
    _dimension = widget.initialDimension;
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

  CompanySize get _companySize => sampleCompanySizes.firstWhere(
        (CompanySize s) => s.id == _sizeId,
        orElse: () => sampleLarge,
      );

  String get _currency => MarketBenchmark.currencyForLocation(_location);

  SalaryRange get _segmentRange => MarketBenchmark.rangeFor(
        role: _role,
        location: _location,
        experience: _experience,
        companySize: _companySize,
      );

  SalaryDistributionDataset get _dataset => SalaryDistributionData.datasetFor(
        dimension: _dimension,
        role: _role,
        location: _location,
        experience: _experience,
        companySize: _companySize,
      );

  double get _referenceSalary {
    final double? initial = widget.initialReferenceSalary;
    if (initial != null && initial.isFinite && initial > 0) {
      return initial;
    }
    return _segmentRange.average;
  }

  void _resetFilters() {
    setState(() {
      _roleId = sampleJobRoles
          .firstWhere(
            (JobRole r) => r.id == widget.initialRole.id,
            orElse: () => sampleJobRoles.first,
          )
          .id;
      _locationId = sampleLocations
          .firstWhere(
            (Location l) => l.id == widget.initialLocation.id,
            orElse: () => sampleLocations.first,
          )
          .id;
      _experienceMinYears = sampleExperienceRanges
          .firstWhere(
            (ExperienceRange e) =>
                e.minYears == widget.initialExperience.minYears,
            orElse: () => sampleMidExperience,
          )
          .minYears;
      _sizeId = sampleCompanySizes
          .firstWhere(
            (CompanySize s) => s.id == widget.initialCompanySize.id,
            orElse: () => sampleLarge,
          )
          .id;
      _dimension = widget.initialDimension;
      _focusedGroupId = null;
    });
  }

  void _openSalaryComparison() {
    if (widget.onOpenSalaryComparison != null) {
      widget.onOpenSalaryComparison!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SalaryComparisonScreen(
          initialSalary: _segmentRange.average,
          initialRole: _role,
          initialLocation: _location,
          initialExperience: _experience,
          initialCompanySize: _companySize,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return SafeArea(top: false, child: _buildBody(context));
    }
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Salary distribution',
        subtitle: 'Minimum, average and maximum ranges',
      ),
      body: SafeArea(top: false, child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color accentText = isDark ? AppColors.tealLight : AppColors.tealDark;

    final SalaryRange range = _segmentRange;
    final String currency = _currency;
    final SalaryDistributionDataset dataset = _dataset;
    final bool anyConverted =
        dataset.points.any((SalaryDistributionPoint p) => p.wasConverted);

    return SingleChildScrollView(
      controller: widget.scrollController,
      key: const Key('salary-distribution-scroll'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Salary distribution',
            style: AppTypography.headlineSmall.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Minimum, average and maximum salary ranges from local sample '
            'data. Average is the midpoint of each range\'s minimum and maximum.',
            style: AppTypography.bodyMedium.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapMd,

          // Segment filters
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Segment filters',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium.copyWith(
                          color: titleColor,
                        ),
                      ),
                    ),
                    AppButton.text(
                      key: const Key('distribution-reset-button'),
                      label: 'Reset',
                      isCompact: true,
                      onPressed: _resetFilters,
                    ),
                  ],
                ),
                AppSpacing.vGapXs,
                KeyedSubtree(
                  key: const Key('distribution-role-dropdown'),
                  child: AppDropdownField<String>(
                    key: ValueKey<String>('dist-role-$_roleId'),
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
                ),
                AppSpacing.vGapSm,
                KeyedSubtree(
                  key: const Key('distribution-location-dropdown'),
                  child: AppDropdownField<String>(
                    key: ValueKey<String>('dist-city-$_locationId'),
                    label: 'City',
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
                ),
                AppSpacing.vGapSm,
                KeyedSubtree(
                  key: const Key('distribution-experience-dropdown'),
                  child: AppDropdownField<int>(
                    key: ValueKey<String>('dist-exp-$_experienceMinYears'),
                    label: 'Experience',
                    initialValue: _experienceMinYears,
                    options: <AppDropdownOption<int>>[
                      for (final ExperienceRange exp in sampleExperienceRanges)
                        AppDropdownOption<int>(
                          value: exp.minYears,
                          label: exp.displayName,
                        ),
                    ],
                    onChanged: (int? value) {
                      if (value != null) {
                        setState(() => _experienceMinYears = value);
                      }
                    },
                  ),
                ),
                AppSpacing.vGapSm,
                KeyedSubtree(
                  key: const Key('distribution-size-dropdown'),
                  child: AppDropdownField<String>(
                    key: ValueKey<String>('dist-size-$_sizeId'),
                    label: 'Company size',
                    initialValue: _sizeId,
                    options: <AppDropdownOption<String>>[
                      for (final CompanySize size in sampleCompanySizes)
                        AppDropdownOption<String>(
                          value: size.id,
                          label: size.label,
                        ),
                    ],
                    onChanged: (String? value) {
                      if (value != null) setState(() => _sizeId = value);
                    },
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.vGapMd,

          // Selected segment summary (min / average / max explicitly)
          AppCard.hero(
            key: const Key('distribution-summary-card'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  '${_role.title} · ${_location.city}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondaryOnDark,
                  ),
                ),
                AppSpacing.vGapXxs,
                Text(
                  '${_experience.displayName} · ${_companySize.label} · $currency',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondaryOnDark,
                  ),
                ),
                AppSpacing.vGapMd,
                _heroStat(
                  'Minimum',
                  CurrencyFormatter.full(range.min, currency),
                  const Key('distribution-hero-minimum'),
                ),
                AppSpacing.vGapXs,
                _heroStat(
                  'Average',
                  CurrencyFormatter.full(range.average, currency),
                  const Key('distribution-hero-average'),
                  highlight: true,
                ),
                AppSpacing.vGapXs,
                _heroStat(
                  'Maximum',
                  CurrencyFormatter.full(range.max, currency),
                  const Key('distribution-hero-maximum'),
                ),
                AppSpacing.vGapMd,
                Text(
                  'Based on ${range.sampleSize} local sample records · Annual $currency',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondaryOnDark,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.vGapLg,

          // Group dimension selector
          Text(
            'Group distribution by',
            style: AppTypography.titleLarge.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Hold the other segment filters constant and compare Minimum, '
            'Average and Maximum across each group.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          AppCard.outlined(
            child: AppDropdownField<SalaryDistributionDimension>(
              key: const Key('distribution-dimension-dropdown'),
              label: 'Distribution dimension',
              initialValue: _dimension,
              options: <AppDropdownOption<SalaryDistributionDimension>>[
                for (final SalaryDistributionDimension dim
                    in SalaryDistributionDimension.values)
                  AppDropdownOption<SalaryDistributionDimension>(
                    value: dim,
                    label: dim.label,
                  ),
              ],
              onChanged: (SalaryDistributionDimension? value) {
                if (value != null) {
                  setState(() {
                    _dimension = value;
                    _focusedGroupId = null;
                  });
                }
              },
            ),
          ),
          AppSpacing.vGapMd,

          // Dataset overall minimum / average / maximum strip
          AppCard.outlined(
            key: const Key('distribution-overall-card'),
            padding: AppSpacing.cardPaddingCompact,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Overall across ${dataset.points.length} groups',
                  style: AppTypography.titleSmall.copyWith(color: titleColor),
                ),
                AppSpacing.vGapXs,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    _overallChip(
                      SalaryDistributionMetric.minimum,
                      dataset.minimum,
                      currency,
                      const Key('distribution-overall-minimum'),
                      isDark,
                    ),
                    _overallChip(
                      SalaryDistributionMetric.average,
                      dataset.average,
                      currency,
                      const Key('distribution-overall-average'),
                      isDark,
                    ),
                    _overallChip(
                      SalaryDistributionMetric.maximum,
                      dataset.maximum,
                      currency,
                      const Key('distribution-overall-maximum'),
                      isDark,
                    ),
                  ],
                ),
                if (anyConverted) ...<Widget>[
                  AppSpacing.vGapSm,
                  Text(
                    'Converted to $currency at fixed offline rates (${MarketBenchmark.fxSummary}).',
                    key: const Key('distribution-fx-note'),
                    style: AppTypography.bodySmall.copyWith(
                      color: accentText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.vGapLg,

          // Reusable chart 1: grouped min/avg/max bars
          AppCard(
            key: const Key('distribution-bar-card'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Minimum, average & maximum bars',
                  maxLines: 2,
                  softWrap: true,
                  style: AppTypography.titleMedium.copyWith(
                    color: titleColor,
                  ),
                ),
                AppSpacing.vGapXxs,
                Text(
                  'By ${_dimension.label.toLowerCase()} · '
                  'Tap legend chips to toggle series, tap a group for exact values.',
                  style: AppTypography.bodySmall.copyWith(color: bodyColor),
                ),
                AppSpacing.vGapMd,
                SalaryDistributionBarChart(
                  key: const Key('salary-distribution-bar-chart'),
                  points: dataset.points,
                  currencyCode: currency,
                  selectedPointId: _focusedGroupId,
                  onPointSelected: (SalaryDistributionPoint point) {
                    setState(() => _focusedGroupId = point.id);
                  },
                ),
              ],
            ),
          ),
          AppSpacing.vGapLg,

          // Reusable chart 2: min-max bands with average marker + reference
          AppCard(
            key: const Key('distribution-range-card'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Salary range bands',
                  style: AppTypography.titleMedium.copyWith(color: titleColor),
                ),
                AppSpacing.vGapXxs,
                Text(
                  'Each band spans Minimum to Maximum; the teal dot marks the '
                  'Average. The dashed navy line shows the segment reference '
                  'average (${CurrencyFormatter.compact(_referenceSalary, currency)}).',
                  style: AppTypography.bodySmall.copyWith(color: bodyColor),
                ),
                AppSpacing.vGapMd,
                SalaryRangeDistributionChart(
                  key: const Key('salary-range-distribution-chart'),
                  points: dataset.points,
                  currencyCode: currency,
                  referenceSalary: _referenceSalary,
                ),
              ],
            ),
          ),
          AppSpacing.vGapLg,
          AppButton.outlined(
            key: const Key('distribution-compare-salary-button'),
            label: 'Compare salary vs market ranges',
            isExpanded: true,
            onPressed: _openSalaryComparison,
          ),
          AppSpacing.vGapMd,
        ],
      ),
    );
  }

  Widget _heroStat(
    String label,
    String value,
    Key valueKey, {
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.tealLight.withValues(alpha: 0.18)
            : AppColors.white.withValues(alpha: 0.08),
        borderRadius: AppRadii.radiusSm,
        border: Border.all(
          color: highlight
              ? AppColors.tealLight.withValues(alpha: 0.45)
              : AppColors.white.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelMedium.copyWith(
                color: highlight
                    ? AppColors.tealLight
                    : AppColors.textSecondaryOnDark,
              ),
            ),
          ),
          AppSpacing.hGapSm,
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                key: valueKey,
                maxLines: 1,
                softWrap: false,
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _overallChip(
    SalaryDistributionMetric metric,
    double value,
    String currency,
    Key valueKey,
    bool isDark,
  ) {
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.surfaceSubtle,
        borderRadius: AppRadii.radiusSm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            metric.label,
            style: AppTypography.labelSmall.copyWith(color: bodyColor),
          ),
          Text(
            CurrencyFormatter.compact(value, currency),
            key: valueKey,
            style: AppTypography.titleSmall.copyWith(color: titleColor),
          ),
        ],
      ),
    );
  }
}
