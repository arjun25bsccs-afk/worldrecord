import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../widgets/widgets.dart';

/// Benchmark tab: explore sample salary bands by role, location, experience
/// and company size, and compare a personal pay figure against the segment.
///
/// Uses only bundled sample data via [MarketBenchmark] (offline-first, no
/// network calls). Safe to embed inside `MainNavigationScreen`'s body.
class BenchmarkScreen extends StatefulWidget {
  const BenchmarkScreen({
    super.key,
    this.scrollController,
    this.initialRole = sampleFlutterRole,
    this.initialLocation = sampleBengaluru,
    this.initialExperience = sampleMidExperience,
    this.initialCompanySize = sampleLarge,
    this.initialPay,
    this.onOpenCompare,
    this.onSavedBenchmark,
  });

  final ScrollController? scrollController;
  final JobRole initialRole;
  final Location initialLocation;
  final ExperienceRange initialExperience;
  final CompanySize initialCompanySize;
  final double? initialPay;

  /// Called when the user taps `Compare offers`. Defaults to a snackbar hint.
  final VoidCallback? onOpenCompare;

  /// Notified when the user saves the current snapshot locally.
  final ValueChanged<BenchmarkResult>? onSavedBenchmark;

  @override
  State<BenchmarkScreen> createState() => _BenchmarkScreenState();
}

class _BenchmarkScreenState extends State<BenchmarkScreen> {
  late String _roleId = widget.initialRole.id;
  late String _locationId = widget.initialLocation.id;
  late int _experienceMinYears = widget.initialExperience.minYears;
  late String _sizeId = widget.initialCompanySize.id;

  final TextEditingController _payController = TextEditingController();
  double? _customPay;
  String? _customPayCurrency;
  String? _payError;
  int _savedSnapshots = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialPay != null) {
      _customPay = widget.initialPay;
      _customPayCurrency = MarketBenchmark.currencyForLocation(
        _location,
      );
      _payController.text = widget.initialPay!.round().toString();
    }
  }

  @override
  void dispose() {
    _payController.dispose();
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

  void _onPayChanged(String raw) {
    final String text = raw.trim();
    final String currency =
        MarketBenchmark.currencyForLocation(_location);
    if (text.isEmpty) {
      setState(() {
        _customPay = null;
        _customPayCurrency = null;
        _payError = null;
      });
      return;
    }

    final double? parsed = double.tryParse(text.replaceAll(',', ''));
    if (parsed == null || parsed < 0 || !parsed.isFinite) {
      setState(() {
        _payError = 'Enter a valid non-negative amount';
      });
      return;
    }

    setState(() {
      _customPay = parsed;
      _customPayCurrency = currency;
      _payError = null;
    });
  }

  void _onLocationChanged(String? value) {
    if (value == null) return;
    final String nextCurrency = MarketBenchmark.currencyForLocation(
      sampleLocations.firstWhere(
        (Location l) => l.id == value,
        orElse: () => sampleBengaluru,
      ),
    );
    setState(() {
      _locationId = value;
      // Clear custom pay if its currency differs from the new market currency
      // so we never compare e.g. INR figures against GBP ranges.
      if (_customPayCurrency != null && _customPayCurrency != nextCurrency) {
        _customPay = null;
        _customPayCurrency = null;
        _payController.clear();
        _payError = null;
      }
    });
  }

  void _handleSave(BenchmarkResult result) {
    setState(() => _savedSnapshots++);
    widget.onSavedBenchmark?.call(result);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('Benchmark snapshot saved locally (demo only).'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _handleCompare() {
    if (widget.onOpenCompare != null) {
      widget.onOpenCompare!();
      return;
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('Open the Compare tab to compare two offers.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  String _ordinal(int value) {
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

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    final double defaultMedian = MarketBenchmark.rangeFor(
      role: _role,
      location: _location,
      experience: _experience,
      companySize: _companySize,
    ).median;
    final double effectivePay = _customPay ?? defaultMedian;
    final BenchmarkResult effectiveResult = MarketBenchmark.resultFor(
      role: _role,
      location: _location,
      experience: _experience,
      companySize: _companySize,
      pay: effectivePay,
    );
    final String currency = effectiveResult.range.currency;
    final double diff = effectiveResult.differenceFromMedian;
    final double diffPercent = effectiveResult.differencePercent;
    final String diffSign = diff >= 0 ? '+' : '-';
    final List<NegotiationTip> tips = effectiveResult.tipsForRole().isNotEmpty
        ? effectiveResult.tipsForRole()
        : sampleNegotiationTips;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        controller: widget.scrollController,
        key: const Key('benchmark-scroll'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Explore market pay',
              style: AppTypography.headlineSmall.copyWith(color: titleColor),
            ),
            AppSpacing.vGapXxs,
            Text(
              'Sample salary bands by role, city, experience and company size. '
              'Figures are illustrative local data.',
              style: AppTypography.bodyMedium.copyWith(color: bodyColor),
            ),
            AppSpacing.vGapMd,

            // Segment filter card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Segment filters',
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapMd,
                  AppDropdownField<String>(
                    key: const Key('benchmark-role-dropdown'),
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
                    key: const Key('benchmark-location-dropdown'),
                    label: 'Location',
                    initialValue: _locationId,
                    options: <AppDropdownOption<String>>[
                      for (final Location location in sampleLocations)
                        AppDropdownOption<String>(
                          value: location.id,
                          label: location.city,
                        ),
                    ],
                    onChanged: _onLocationChanged,
                  ),
                  AppSpacing.vGapSm,
                  AppDropdownField<int>(
                    key: const Key('benchmark-experience-dropdown'),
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
                    onChanged: (int? value) {
                      if (value != null) {
                        setState(() => _experienceMinYears = value);
                      }
                    },
                  ),
                  AppSpacing.vGapSm,
                  AppDropdownField<String>(
                    key: const Key('benchmark-size-dropdown'),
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
                  AppSpacing.vGapSm,
                  AppTextField.currency(
                    key: const Key('benchmark-salary-field'),
                    controller: _payController,
                    label: 'Your annual pay (optional)',
                    hint: 'Median: ${CurrencyFormatter.compact(effectiveResult.range.median, currency)}',
                    currencySymbol: CurrencyFormatter.symbolFor(currency),
                    errorText: _payError,
                    onChanged: _onPayChanged,
                    onSubmitted: _onPayChanged,
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    'Leave blank to benchmark against the median · $currency, annual',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,

            // Result hero
            AppCard.hero(
              key: const Key('benchmark-result-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      _HeroBadge(label: effectiveResult.position.label),
                      _HeroBadge(
                        label:
                            '${effectiveResult.confidence.toUpperCase()} confidence',
                      ),
                    ],
                  ),
                  AppSpacing.vGapMd,
                  Text(
                    'Estimated market median',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondaryOnDark,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      CurrencyFormatter.full(
                        effectiveResult.marketMedian,
                        currency,
                      ),
                      key: const Key('benchmark-median-amount'),
                      maxLines: 1,
                      style: AppTypography.amountLarge.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    '${_role.title} · ${_location.city} · ${_experience.displayName}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondaryOnDark,
                    ),
                  ),
                  AppSpacing.vGapLg,
                  SalaryRangeBar(
                    range: effectiveResult.range,
                    markerValue: effectivePay,
                    onDark: true,
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,

            // Position breakdown
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Your position',
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapSm,
                  _KeyValueLine(
                    label: 'Pay used',
                    value: CurrencyFormatter.full(effectivePay, currency),
                    valueColor: titleColor,
                    labelColor: bodyColor,
                  ),
                  Divider(
                    height: AppSpacing.lg,
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  _KeyValueLine(
                    label: 'Vs median',
                    value:
                        '$diffSign${CurrencyFormatter.full(diff.abs(), currency)} (${diffPercent >= 0 ? '+' : ''}${diffPercent.toStringAsFixed(1)}%)',
                    valueColor: diff.abs() < 1
                        ? titleColor
                        : (isDark ? AppColors.tealLight : AppColors.tealDark),
                    labelColor: bodyColor,
                  ),
                  Divider(
                    height: AppSpacing.lg,
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  _KeyValueLine(
                    label: 'Estimated rank',
                    value: '${_ordinal(effectiveResult.percentile.round())} percentile',
                    valueColor: titleColor,
                    labelColor: bodyColor,
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    'Based on ${effectiveResult.sampleSize} local sample records.',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,
            AppButton.primary(
              key: const Key('benchmark-compare-cta'),
              label: 'Compare offers',
              icon: Icons.compare_arrows_rounded,
              isExpanded: true,
              onPressed: _handleCompare,
            ),
            AppSpacing.vGapSm,
            AppButton.outlined(
              key: const Key('benchmark-save-button'),
              label: _savedSnapshots == 0
                  ? 'Save snapshot'
                  : 'Saved ($_savedSnapshots)',
              icon: Icons.bookmark_outline_rounded,
              isExpanded: true,
              onPressed: () => _handleSave(effectiveResult),
            ),
            AppSpacing.vGapXl,

            Text(
              'Negotiation tips for this segment',
              style: AppTypography.titleLarge.copyWith(color: titleColor),
            ),
            AppSpacing.vGapXs,
            Text(
              'Tap and hold a script to select and copy.',
              style: AppTypography.bodySmall.copyWith(color: bodyColor),
            ),
            AppSpacing.vGapMd,
            for (int i = 0; i < tips.length; i++) ...<Widget>[
              if (i > 0) AppSpacing.vGapSm,
              NegotiationTipCard(tip: tips[i]),
            ],
            AppSpacing.vGapMd,
          ],
        ),
      ),
    );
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

class _KeyValueLine extends StatelessWidget {
  const _KeyValueLine({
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
