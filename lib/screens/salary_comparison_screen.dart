import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/benchmark_form_validators.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../utils/salary_comparison.dart';
import '../widgets/widgets.dart';

/// Salary comparison screen (M12).
///
/// Displays the user's entered annual salary against sample market salary
/// ranges and highlights one of three clearly labelled indicators:
/// **Below market**, **Market range** and **Above market**.
///
/// Offline-first: every figure comes from bundled `sample_data.dart` and
/// deterministic `MarketBenchmark` ranges (converted with fixed offline FX
/// rates). No network calls, emails or live market feeds are used.
class SalaryComparisonScreen extends StatefulWidget {
  const SalaryComparisonScreen({
    super.key,
    this.scrollController,
    this.embedded = false,
    this.initialSalary,
    this.initialRole = sampleFlutterRole,
    this.initialLocation = sampleBengaluru,
    this.initialExperience = sampleMidExperience,
    this.initialCompanySize = sampleLarge,
    this.initialDimension = SalaryComparisonDimension.role,
    this.onOpenOfferComparison,
  });

  final ScrollController? scrollController;

  /// When true, renders only the scrollable body (for embedding in a shell
  /// `Scaffold`); when false, renders its own `Scaffold` and [AppTopBar].
  final bool embedded;

  /// User's entered annual salary in [initialLocation]'s currency. Defaults
  /// to that segment's sample median when omitted.
  final double? initialSalary;

  final JobRole initialRole;
  final Location initialLocation;
  final ExperienceRange initialExperience;
  final CompanySize initialCompanySize;
  final SalaryComparisonDimension initialDimension;

  /// Hook for jumping to Offer A vs Offer B comparison. Defaults to popping
  /// this route when pushed, or a local hint when shown standalone.
  final VoidCallback? onOpenOfferComparison;

  @override
  State<SalaryComparisonScreen> createState() => _SalaryComparisonScreenState();
}

class _SalaryComparisonScreenState extends State<SalaryComparisonScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _salaryController = TextEditingController();

  late String _roleId;
  late String _locationId;
  late int _experienceMinYears;
  late String _sizeId;
  late SalaryComparisonDimension _dimension;
  late double _validPay;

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

    final double median = MarketBenchmark.rangeFor(
      role: _role,
      location: _location,
      experience: _experience,
      companySize: _companySize,
    ).median;
    final double? initial = widget.initialSalary;
    if (initial != null &&
        initial.isFinite &&
        initial > 0 &&
        initial < BenchmarkFormValidators.maxSalaryAmount) {
      _validPay = initial;
    } else {
      _validPay = median;
    }
    _salaryController.text = _validPay.round().toString();
  }

  @override
  void dispose() {
    _salaryController.dispose();
    super.dispose();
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

  MarketRangeComparison get _primary => SalaryComparisonData.primaryComparison(
        salary: _validPay,
        role: _role,
        location: _location,
        experience: _experience,
        companySize: _companySize,
      );

  void _setSalary(double amount) {
    final double rounded = amount.roundToDouble();
    _validPay = rounded;
    _salaryController.text = rounded.toStringAsFixed(0);
  }

  void _onSalaryChanged(String raw) {
    final double? parsed = BenchmarkFormValidators.parseSalary(raw);
    if (parsed != null && BenchmarkFormValidators.currentSalary(raw) == null) {
      setState(() => _validPay = parsed);
    }
  }

  void _onLocationChanged(String? value) {
    if (value == null) return;
    final Location next = sampleLocations.firstWhere(
      (Location l) => l.id == value,
      orElse: () => sampleBengaluru,
    );
    final String oldCurrency = _currency;
    final String newCurrency = MarketBenchmark.currencyForLocation(next);

    setState(() {
      _locationId = next.id;
      if (oldCurrency != newCurrency) {
        final bool hasValidSalary = BenchmarkFormValidators.isValidSalary(
          _salaryController.text,
        );
        if (hasValidSalary) {
          _setSalary(
            MarketBenchmark.convert(_validPay, oldCurrency, newCurrency),
          );
        } else {
          _setSalary(
            MarketBenchmark.rangeFor(
              role: _role,
              location: next,
              experience: _experience,
              companySize: _companySize,
            ).median,
          );
        }
      }
    });
  }

  void _applySampleBand(MarketSalaryIndicator preset) {
    FocusManager.instance.primaryFocus?.unfocus();
    final SalaryRange range = MarketBenchmark.rangeFor(
      role: _role,
      location: _location,
      experience: _experience,
      companySize: _companySize,
    );
    final double nextPay = switch (preset) {
      MarketSalaryIndicator.belowMarket =>
        ((range.min * 0.8) < 1 ? 1 : range.min * 0.8).roundToDouble(),
      MarketSalaryIndicator.marketRange => range.median.roundToDouble(),
      MarketSalaryIndicator.aboveMarket => (range.max * 1.2).roundToDouble(),
    };
    setState(() => _setSalary(nextPay));
  }

  void _applySegmentFromRow(MarketRangeComparison row) {
    FocusManager.instance.primaryFocus?.unfocus();
    final String oldCurrency = _currency;
    final String newCurrency =
        MarketBenchmark.currencyForLocation(row.location);
    setState(() {
      _roleId = row.role.id;
      _locationId = row.location.id;
      _experienceMinYears = row.experience.minYears;
      _sizeId = row.companySize.id;
      if (oldCurrency != newCurrency) {
        _setSalary(
            MarketBenchmark.convert(_validPay, oldCurrency, newCurrency));
      }
    });
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Main segment set to ${row.title}, ${row.location.city} (sample data).',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _resetForm() {
    FocusManager.instance.primaryFocus?.unfocus();
    // Reset first: TextFormField.reset() restores its mount-time initialValue,
    // so the desired salary text is applied afterwards below.
    _formKey.currentState?.reset();

    final double fallbackMedian = MarketBenchmark.rangeFor(
      role: widget.initialRole,
      location: widget.initialLocation,
      experience: widget.initialExperience,
      companySize: widget.initialCompanySize,
    ).median;
    final double? initial = widget.initialSalary;
    final double targetPay = initial != null &&
            initial.isFinite &&
            initial > 0 &&
            initial < BenchmarkFormValidators.maxSalaryAmount
        ? initial
        : fallbackMedian;

    setState(() {
      _roleId = widget.initialRole.id;
      _locationId = widget.initialLocation.id;
      _experienceMinYears = widget.initialExperience.minYears;
      _sizeId = widget.initialCompanySize.id;
      _dimension = widget.initialDimension;
      _validPay = targetPay;
      _salaryController.text = targetPay.round().toString();
    });
  }

  void _openOfferComparison() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (widget.onOpenOfferComparison != null) {
      widget.onOpenOfferComparison!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('Open the Compare tab to compare two job offers.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return SafeArea(top: false, child: _buildBody(context));
    }
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final bool compactKeyboard =
        keyboardInset > 0 && MediaQuery.sizeOf(context).height < 450;

    return Scaffold(
      appBar: compactKeyboard
          ? null
          : const AppTopBar(
              title: 'Salary comparison',
              subtitle: 'Your salary vs market ranges',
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

    final MarketRangeComparison primary = _primary;
    final SalaryRange range = primary.range;
    final String currency = range.currency;
    final MarketSalaryIndicator currentBand = primary.indicator;
    final List<MarketRangeComparison> comparisons =
        SalaryComparisonData.comparisonsFor(
      dimension: _dimension,
      salary: _validPay,
      role: _role,
      location: _location,
      experience: _experience,
      companySize: _companySize,
    );

    return SingleChildScrollView(
      controller: widget.scrollController,
      key: const Key('salary-comparison-scroll'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Where your salary stands',
            style: AppTypography.headlineSmall.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Compare your salary with sample market ranges and see whether '
            'it is below market, in the market range or above market.',
            style: AppTypography.bodyMedium.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapMd,

          // Validated salary and segment inputs
          KeyedSubtree(
            key: const Key('salary-comparison-form'),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Your salary & segment',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium.copyWith(
                              color: titleColor,
                            ),
                          ),
                        ),
                        AppButton.text(
                          key: const Key('salary-comparison-reset-button'),
                          label: 'Reset',
                          isCompact: true,
                          onPressed: _resetForm,
                        ),
                      ],
                    ),
                    AppSpacing.vGapXs,

                    AppTextField.currency(
                      key: const Key('salary-comparison-salary-field'),
                      controller: _salaryController,
                      label: 'Current salary',
                      suffixText: currency,
                      currencySymbol: CurrencyFormatter.symbolFor(currency),
                      helperText: 'Annual pay in $currency (required)',
                      validator: BenchmarkFormValidators.currentSalary,
                      onChanged: _onSalaryChanged,
                      onSubmitted: (_) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                    ),
                    AppSpacing.vGapSm,

                    // Quick sample salaries that demonstrate each indicator.
                    Text(
                      'Try a sample salary in this market',
                      style: AppTypography.labelMedium.copyWith(
                        color: bodyColor,
                      ),
                    ),
                    AppSpacing.vGapXs,
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: <Widget>[
                        AppButton.outlined(
                          key: const Key('salary-comparison-sample-low'),
                          label: 'Sample low',
                          isCompact: true,
                          onPressed: () => _applySampleBand(
                            MarketSalaryIndicator.belowMarket,
                          ),
                        ),
                        AppButton.outlined(
                          key: const Key('salary-comparison-sample-mid'),
                          label: 'Sample mid',
                          isCompact: true,
                          onPressed: () => _applySampleBand(
                            MarketSalaryIndicator.marketRange,
                          ),
                        ),
                        AppButton.outlined(
                          key: const Key('salary-comparison-sample-high'),
                          label: 'Sample high',
                          isCompact: true,
                          onPressed: () => _applySampleBand(
                            MarketSalaryIndicator.aboveMarket,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vGapMd,

                    KeyedSubtree(
                      key: const Key('salary-comparison-role-dropdown'),
                      child: AppDropdownField<String>(
                        key: ValueKey<String>('salary-role-$_roleId'),
                        label: 'Job role',
                        initialValue: _roleId,
                        options: <AppDropdownOption<String>>[
                          for (final JobRole role in sampleJobRoles)
                            AppDropdownOption<String>(
                              value: role.id,
                              label: role.title,
                            ),
                        ],
                        validator: BenchmarkFormValidators.jobRole,
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() => _roleId = value);
                          }
                        },
                      ),
                    ),
                    AppSpacing.vGapSm,

                    KeyedSubtree(
                      key: const Key('salary-comparison-location-dropdown'),
                      child: AppDropdownField<String>(
                        key: ValueKey<String>('salary-city-$_locationId'),
                        label: 'City',
                        initialValue: _locationId,
                        options: <AppDropdownOption<String>>[
                          for (final Location location in sampleLocations)
                            AppDropdownOption<String>(
                              value: location.id,
                              label: location.city,
                            ),
                        ],
                        validator: BenchmarkFormValidators.city,
                        onChanged: _onLocationChanged,
                      ),
                    ),
                    AppSpacing.vGapSm,

                    KeyedSubtree(
                      key: const Key('salary-comparison-experience-dropdown'),
                      child: AppDropdownField<int>(
                        key: ValueKey<String>(
                          'salary-exp-$_experienceMinYears',
                        ),
                        label: 'Experience',
                        initialValue: _experienceMinYears,
                        options: <AppDropdownOption<int>>[
                          for (final ExperienceRange exp
                              in sampleExperienceRanges)
                            AppDropdownOption<int>(
                              value: exp.minYears,
                              label: exp.displayName,
                            ),
                        ],
                        validator: BenchmarkFormValidators.experience,
                        onChanged: (int? value) {
                          if (value != null) {
                            setState(() => _experienceMinYears = value);
                          }
                        },
                      ),
                    ),
                    AppSpacing.vGapSm,

                    KeyedSubtree(
                      key: const Key('salary-comparison-size-dropdown'),
                      child: AppDropdownField<String>(
                        key: ValueKey<String>('salary-size-$_sizeId'),
                        label: 'Company size',
                        initialValue: _sizeId,
                        options: <AppDropdownOption<String>>[
                          for (final CompanySize size in sampleCompanySizes)
                            AppDropdownOption<String>(
                              value: size.id,
                              label: size.label,
                            ),
                        ],
                        validator: BenchmarkFormValidators.companySize,
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() => _sizeId = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AppSpacing.vGapMd,

          // Primary result hero
          AppCard.hero(
            key: const Key('salary-comparison-hero'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Your salary · $currency',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondaryOnDark,
                  ),
                ),
                AppSpacing.vGapXxs,
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.full(_validPay, currency),
                    key: const Key('salary-comparison-salary-amount'),
                    maxLines: 1,
                    style: AppTypography.amountLarge.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
                AppSpacing.vGapSm,
                MarketIndicatorBadge(
                  key: const Key('salary-comparison-hero-badge'),
                  indicator: currentBand,
                  caption: primary.vsMedianLabel,
                  onDark: true,
                ),
                AppSpacing.vGapSm,
                Text(
                  SalaryComparisonData.describePosition(_validPay, range),
                  key: const Key('salary-comparison-hero-detail'),
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.white,
                  ),
                ),
                AppSpacing.vGapXxs,
                Text(
                  primary.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondaryOnDark,
                  ),
                ),
                AppSpacing.vGapMd,
                SalaryRangeBar(
                  range: range,
                  markerValue: _validPay,
                  onDark: true,
                ),
              ],
            ),
          ),
          AppSpacing.vGapMd,

          // Three named indicators + 3-zone comparison track
          AppCard(
            key: const Key('salary-comparison-zones-card'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Market comparison indicators',
                  style: AppTypography.titleMedium.copyWith(color: titleColor),
                ),
                AppSpacing.vGapXxs,
                Text(
                  'Your salary compared with the sample market minimum and '
                  'maximum (${CurrencyFormatter.compact(range.min, currency)}'
                  ' – ${CurrencyFormatter.compact(range.max, currency)}).',
                  style: AppTypography.bodySmall.copyWith(color: bodyColor),
                ),
                AppSpacing.vGapMd,
                SalaryComparisonBar(
                  key: const Key('salary-comparison-bar'),
                  range: range,
                  markerValue: _validPay,
                ),
                AppSpacing.vGapMd,
                for (int i = 0;
                    i < MarketSalaryIndicator.values.length;
                    i++) ...<Widget>[
                  if (i > 0) AppSpacing.vGapXs,
                  _buildIndicatorTile(
                    indicator: MarketSalaryIndicator.values[i],
                    range: range,
                    isActive: MarketSalaryIndicator.values[i] == currentBand,
                    isDark: isDark,
                    titleColor: titleColor,
                    bodyColor: bodyColor,
                    accentText: accentText,
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.vGapLg,

          // Comparison against multiple sample market ranges
          Text(
            'Compare across market ranges',
            style: AppTypography.titleLarge.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Ranges are converted to $currency at fixed offline FX rates. '
            'Tap a range card to make it your main segment.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          AppCard.outlined(
            padding: AppSpacing.cardPaddingCompact,
            child: AppDropdownField<SalaryComparisonDimension>(
              key: const Key('salary-comparison-dimension-dropdown'),
              label: 'Compare salary against',
              initialValue: _dimension,
              options: <AppDropdownOption<SalaryComparisonDimension>>[
                for (final SalaryComparisonDimension dimension
                    in SalaryComparisonDimension.values)
                  AppDropdownOption<SalaryComparisonDimension>(
                    value: dimension,
                    label: dimension.label,
                  ),
              ],
              onChanged: (SalaryComparisonDimension? value) {
                if (value != null) {
                  setState(() => _dimension = value);
                }
              },
            ),
          ),
          AppSpacing.vGapMd,

          for (int i = 0; i < comparisons.length; i++) ...<Widget>[
            if (i > 0) AppSpacing.vGapSm,
            _buildComparisonCard(
              comparisons[i],
              isDark: isDark,
              titleColor: titleColor,
              bodyColor: bodyColor,
              accentText: accentText,
            ),
          ],
          AppSpacing.vGapLg,
          AppButton.outlined(
            key: const Key('salary-comparison-offer-compare-button'),
            label: 'Compare two job offers',
            isExpanded: true,
            onPressed: _openOfferComparison,
          ),
          AppSpacing.vGapMd,
        ],
      ),
    );
  }

  Widget _buildIndicatorTile({
    required MarketSalaryIndicator indicator,
    required SalaryRange range,
    required bool isActive,
    required bool isDark,
    required Color titleColor,
    required Color bodyColor,
    required Color accentText,
  }) {
    final Key tileKey = switch (indicator) {
      MarketSalaryIndicator.belowMarket =>
        const Key('salary-comparison-indicator-below'),
      MarketSalaryIndicator.marketRange =>
        const Key('salary-comparison-indicator-market'),
      MarketSalaryIndicator.aboveMarket =>
        const Key('salary-comparison-indicator-above'),
    };

    final String boundLabel = switch (indicator) {
      MarketSalaryIndicator.belowMarket =>
        'Below ${CurrencyFormatter.compact(range.min, range.currency)}',
      MarketSalaryIndicator.marketRange =>
        '${CurrencyFormatter.compact(range.min, range.currency)} – '
            '${CurrencyFormatter.compact(range.max, range.currency)}',
      MarketSalaryIndicator.aboveMarket =>
        'Above ${CurrencyFormatter.compact(range.max, range.currency)}',
    };

    final Color iconColor = isActive
        ? accentText
        : (isDark ? AppColors.textSecondaryOnDark : AppColors.navyMuted);

    return AppCard(
      key: tileKey,
      variant: isActive ? AppCardVariant.accent : AppCardVariant.outlined,
      padding: AppSpacing.listItemPadding,
      semanticLabel: isActive
          ? '${indicator.label} indicator, active for your salary'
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
                  style: AppTypography.titleSmall.copyWith(color: titleColor),
                ),
                AppSpacing.vGapXxs,
                Text(
                  isActive ? 'Your salary is here · $boundLabel' : boundLabel,
                  style: AppTypography.bodySmall.copyWith(
                    color: isActive ? accentText : bodyColor,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          if (isActive) ...<Widget>[
            AppSpacing.hGapXs,
            Icon(Icons.check_circle_rounded, size: 20, color: accentText),
          ],
        ],
      ),
    );
  }

  Widget _buildComparisonCard(
    MarketRangeComparison row, {
    required bool isDark,
    required Color titleColor,
    required Color bodyColor,
    required Color accentText,
  }) {
    return AppCard(
      key: Key('salary-comparison-row-${row.id}'),
      onTap: () => _applySegmentFromRow(row),
      semanticLabel: 'Use ${row.title} as main comparison segment',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            row.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleSmall.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            row.subtitle,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXs,
          MarketIndicatorBadge(
            key: Key('salary-comparison-row-badge-${row.id}'),
            indicator: row.indicator,
            caption: row.vsMedianLabel,
            compact: true,
          ),
          AppSpacing.vGapSm,
          SalaryRangeBar(
            range: row.range,
            markerValue: row.salary,
          ),
          AppSpacing.vGapXs,
          Text(
            'Percentile ${row.percentile.round()} · Tap to focus',
            style: AppTypography.labelSmall.copyWith(color: accentText),
          ),
        ],
      ),
    );
  }
}
