import 'package:material_ui/material_ui.dart';

import '../data/sample_data_repository.dart';
import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/benchmark_form_validators.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../widgets/widgets.dart';
import 'benchmark_detail_screen.dart';
import 'negotiation_tips_screen.dart';
import 'salary_comparison_screen.dart';
import 'salary_distribution_screen.dart';

/// Salary benchmark screen (Benchmark tab, M11).
///
/// Provides a validated five-field benchmarking form — job role, city,
/// experience, company size and current annual salary — backed by a real
/// [Form] and [BenchmarkFormValidators]. Includes bundled sample presets from
/// `sampleSalaryEntries` and deterministic market ranges via [MarketBenchmark].
///
/// Offline-first: no network calls, no emails, bundled sample data only. Safe
/// to embed inside `MainNavigationScreen`'s body.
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
    this.onBenchmarkSubmitted,
    this.onOpenSalaryComparison,
    this.onOpenSalaryDistribution,
    this.onOpenBenchmarkDetail,
    this.onOpenNegotiationTips,
  });

  final ScrollController? scrollController;
  final JobRole initialRole;
  final Location initialLocation;
  final ExperienceRange initialExperience;
  final CompanySize initialCompanySize;
  final double? initialPay;

  /// Called when the user taps `Compare offers` with a valid form.
  /// Defaults to a snackbar hint.
  final VoidCallback? onOpenCompare;

  /// Notified when the user saves a valid snapshot locally.
  final ValueChanged<BenchmarkResult>? onSavedBenchmark;

  /// Notified when `Run benchmark` is tapped and all form fields validate.
  final ValueChanged<BenchmarkResult>? onBenchmarkSubmitted;

  /// Optional override for opening the salary comparison screen. Defaults to
  /// pushing `SalaryComparisonScreen` pre-filled with the entered salary and
  /// segment when all form fields are valid.
  final VoidCallback? onOpenSalaryComparison;

  /// Optional override for opening the M13 salary distribution charts.
  /// Defaults to pushing `SalaryDistributionScreen` pre-filled with the
  /// selected role, city, experience and company size.
  final VoidCallback? onOpenSalaryDistribution;

  /// Optional override for opening the M18 detailed benchmark page. Defaults
  /// to pushing `BenchmarkDetailScreen` pre-filled with the selected segment
  /// and current valid pay when all form fields are valid.
  final VoidCallback? onOpenBenchmarkDetail;

  /// Optional override for opening the M16 negotiation tips guide. Defaults
  /// to pushing `NegotiationTipsScreen` pre-filled with the selected segment.
  final VoidCallback? onOpenNegotiationTips;

  @override
  State<BenchmarkScreen> createState() => _BenchmarkScreenState();
}

class _BenchmarkScreenState extends State<BenchmarkScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _payController = TextEditingController();
  final TextEditingController _roleSearchController = TextEditingController();
  final TextEditingController _benchmarkSearchController =
      TextEditingController();

  String _roleQuery = '';
  String _benchmarkQuery = '';
  JobRoleSortOrder _roleSort = JobRoleSortOrder.defaultOrder;
  SalaryBenchmarkSortOrder _benchmarkSort =
      SalaryBenchmarkSortOrder.defaultOrder;

  late String _roleId;
  late String _locationId;
  late int _experienceMinYears;
  late String _sizeId;

  /// Last valid annual pay used for live result previews.
  late double _validPay;

  /// Last result explicitly submitted via `Run benchmark`.
  BenchmarkResult? _lastRunResult;
  int _savedSnapshots = 0;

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

    final double defaultMedian = MarketBenchmark.rangeFor(
      role: _role,
      location: _location,
      experience: _experience,
      companySize: _companySize,
    ).median;

    final double? initialPay = widget.initialPay;
    final double fallbackPay = defaultMedian;
    if (initialPay != null &&
        initialPay.isFinite &&
        initialPay > 0 &&
        initialPay < BenchmarkFormValidators.maxSalaryAmount) {
      _validPay = initialPay;
    } else {
      _validPay = fallbackPay;
    }
    _payController.text = (initialPay ?? fallbackPay).round().toString();
  }

  @override
  void dispose() {
    _payController.dispose();
    _roleSearchController.dispose();
    _benchmarkSearchController.dispose();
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

  double get _defaultMedian => MarketBenchmark.rangeFor(
        role: _role,
        location: _location,
        experience: _experience,
        companySize: _companySize,
      ).median;

  BenchmarkResult get _currentResult => MarketBenchmark.resultFor(
        role: _role,
        location: _location,
        experience: _experience,
        companySize: _companySize,
        pay: _validPay,
      );

  SalaryEntry? get _activePreset {
    for (final SalaryEntry entry in sampleSalaryEntries) {
      final double? salary = BenchmarkFormValidators.parseSalary(
        _payController.text,
      );
      if (entry.role.id == _roleId &&
          entry.location.id == _locationId &&
          entry.experience.minYears == _experienceMinYears &&
          entry.companySize.id == _sizeId &&
          salary != null &&
          salary.round() == entry.baseSalary.round()) {
        return entry;
      }
    }
    return null;
  }

  void _onPayChanged(String raw) {
    final double? parsed = BenchmarkFormValidators.parseSalary(raw);
    if (parsed != null && BenchmarkFormValidators.currentSalary(raw) == null) {
      setState(() => _validPay = parsed);
    }
  }

  void _onLocationChanged(String? value) {
    if (value == null) return;
    final Location nextLocation = sampleLocations.firstWhere(
      (Location l) => l.id == value,
      orElse: () => sampleBengaluru,
    );
    final String currentCurrency =
        MarketBenchmark.currencyForLocation(_location);
    final String nextCurrency =
        MarketBenchmark.currencyForLocation(nextLocation);

    double nextPay = _validPay;
    if (nextCurrency != currentCurrency) {
      final double? entered = BenchmarkFormValidators.isValidSalary(
        _payController.text,
      )
          ? BenchmarkFormValidators.parseSalary(_payController.text)
          : null;
      // Convert valid pay at offline FX rates; fall back to the new market's
      // sample median when the field is empty or invalid so currency and amount
      // never mismatch and the required salary field stays usable.
      nextPay = entered != null
          ? MarketBenchmark.convert(entered, currentCurrency, nextCurrency)
          : MarketBenchmark.rangeFor(
              role: _role,
              location: nextLocation,
              experience: _experience,
              companySize: _companySize,
            ).median;
    }

    setState(() {
      _locationId = nextLocation.id;
      if (nextCurrency != currentCurrency) {
        _validPay = nextPay;
        _payController.text = nextPay.round().toString();
      }
    });
  }

  void _applyPreset(SalaryEntry entry) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _roleId = entry.role.id;
      _locationId = entry.location.id;
      _experienceMinYears = entry.experience.minYears;
      _sizeId = entry.companySize.id;
      final double pay =
          entry.baseSalary > 0 ? entry.baseSalary : entry.totalCompensation;
      _validPay = pay;
      _payController.text = pay.round().toString();
    });
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Sample applied: ${entry.role.title}, ${entry.location.city} (offline data).',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _resetForm() {
    FocusManager.instance.primaryFocus?.unfocus();
    final double defaultPay = widget.initialPay ??
        MarketBenchmark.rangeFor(
          role: widget.initialRole,
          location: widget.initialLocation,
          experience: widget.initialExperience,
          companySize: widget.initialCompanySize,
        ).median;

    setState(() {
      _roleId = widget.initialRole.id;
      _locationId = widget.initialLocation.id;
      _experienceMinYears = widget.initialExperience.minYears;
      _sizeId = widget.initialCompanySize.id;
      _validPay = BenchmarkFormValidators.isValidSalary(
        defaultPay.round().toString(),
      )
          ? defaultPay
          : _defaultMedian;
      _payController.text = _validPay.round().toString();
      _lastRunResult = null;
    });
  }

  void _selectDirectoryRole(JobRole role) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _roleId = role.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Role selected: ${role.title} (offline sample).'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _applyBenchmarkItem(SalaryBenchmarkItem item) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _roleId = item.role.id;
      _locationId = item.location.id;
      _experienceMinYears = item.experience.minYears;
      _sizeId = item.companySize.id;
      _validPay = item.range.median;
      _payController.text = item.range.median.round().toString();
    });
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Benchmark loaded: ${item.role.title} in ${item.location.city}.',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _resetRoleListControls() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _roleSearchController.clear();
      _roleQuery = '';
      _roleSort = JobRoleSortOrder.defaultOrder;
    });
  }

  void _resetBenchmarkListControls() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _benchmarkSearchController.clear();
      _benchmarkQuery = '';
      _benchmarkSort = SalaryBenchmarkSortOrder.defaultOrder;
    });
  }

  List<JobRole> get _visibleRoles => SampleDataRepository.queryJobRoles(
        query: _roleQuery,
        sort: _roleSort,
        referenceLocation: _location,
      );

  List<SalaryBenchmarkItem> get _visibleBenchmarks =>
      SampleDataRepository.querySalaryBenchmarks(
        query: _benchmarkQuery,
        sort: _benchmarkSort,
      );

  Widget _buildRoleDirectorySection({
    required Color titleColor,
    required Color bodyColor,
    required Color accentText,
  }) {
    final List<JobRole> roles = _visibleRoles;
    return AppCard.outlined(
      key: const Key('benchmark-roles-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Job roles',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleMedium.copyWith(
                  color: titleColor,
                ),
              ),
              AppButton.text(
                key: const Key('benchmark-role-filter-reset'),
                label: 'Reset roles',
                isCompact: true,
                onPressed: _resetRoleListControls,
              ),
            ],
          ),
          Text(
            '${roles.length} of ${SampleDataRepository.jobRoles.length} roles · '
            '${_location.city} medians',
            key: const Key('benchmark-role-count'),
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXs,
          AppTextField.search(
            key: const Key('benchmark-role-search'),
            controller: _roleSearchController,
            hint: 'Search roles, teams or levels',
            onChanged: (String value) => setState(() => _roleQuery = value),
          ),
          AppSpacing.vGapXs,
          KeyedSubtree(
            key: const Key('benchmark-role-sort-dropdown'),
            child: AppDropdownField<JobRoleSortOrder>(
              key: ValueKey<String>(
                'benchmark-role-sort-${_roleSort.name}',
              ),
              label: 'Sort roles by',
              initialValue: _roleSort,
              options: const <AppDropdownOption<JobRoleSortOrder>>[
                AppDropdownOption<JobRoleSortOrder>(
                  value: JobRoleSortOrder.defaultOrder,
                  label: 'Curated role order',
                ),
                AppDropdownOption<JobRoleSortOrder>(
                  value: JobRoleSortOrder.titleAscending,
                  label: 'Role A–Z',
                ),
                AppDropdownOption<JobRoleSortOrder>(
                  value: JobRoleSortOrder.titleDescending,
                  label: 'Role Z–A',
                ),
                AppDropdownOption<JobRoleSortOrder>(
                  value: JobRoleSortOrder.medianPayDescending,
                  label: 'Highest median pay',
                ),
                AppDropdownOption<JobRoleSortOrder>(
                  value: JobRoleSortOrder.medianPayAscending,
                  label: 'Lowest median pay',
                ),
              ],
              onChanged: (JobRoleSortOrder? value) {
                if (value != null) {
                  setState(() => _roleSort = value);
                }
              },
            ),
          ),
          AppSpacing.vGapSm,
          if (roles.isEmpty)
            _EmptyFilterResult(
              key: const Key('benchmark-roles-empty'),
              message: 'No job roles match your search.',
              actionLabel: 'Clear role filters',
              onAction: _resetRoleListControls,
            )
          else
            for (int i = 0; i < roles.length; i++) ...<Widget>[
              if (i > 0) AppSpacing.vGapXs,
              _RoleDirectoryItemCard(
                key: Key('benchmark-role-item-${roles[i].id}'),
                role: roles[i],
                referenceRange: MarketBenchmark.rangeFor(
                  role: roles[i],
                  location: _location,
                ),
                cityName: _location.city,
                selected: roles[i].id == _roleId,
                titleColor: titleColor,
                bodyColor: bodyColor,
                accentColor: accentText,
                onTap: () => _selectDirectoryRole(roles[i]),
              ),
            ],
        ],
      ),
    );
  }

  Widget _buildBenchmarkListSection({
    required Color titleColor,
    required Color bodyColor,
    required Color accentText,
  }) {
    final List<SalaryBenchmarkItem> items = _visibleBenchmarks;
    return AppCard.outlined(
      key: const Key('benchmark-salary-list-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Salary benchmarks',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleMedium.copyWith(
                  color: titleColor,
                ),
              ),
              AppButton.text(
                key: const Key('benchmark-salary-filter-reset'),
                label: 'Reset list',
                isCompact: true,
                onPressed: _resetBenchmarkListControls,
              ),
            ],
          ),
          Text(
            '${items.length} of ${SampleDataRepository.salaryBenchmarks.length} '
            'benchmarks · Local sample bands',
            key: const Key('benchmark-salary-count'),
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXs,
          AppTextField.search(
            key: const Key('benchmark-salary-search'),
            controller: _benchmarkSearchController,
            hint: 'Search benchmark by role, city or currency',
            onChanged: (String value) =>
                setState(() => _benchmarkQuery = value),
          ),
          AppSpacing.vGapXs,
          KeyedSubtree(
            key: const Key('benchmark-salary-sort-dropdown'),
            child: AppDropdownField<SalaryBenchmarkSortOrder>(
              key: ValueKey<String>(
                'benchmark-salary-sort-${_benchmarkSort.name}',
              ),
              label: 'Sort benchmarks by',
              initialValue: _benchmarkSort,
              options: const <AppDropdownOption<SalaryBenchmarkSortOrder>>[
                AppDropdownOption<SalaryBenchmarkSortOrder>(
                  value: SalaryBenchmarkSortOrder.defaultOrder,
                  label: 'Curated benchmark order',
                ),
                AppDropdownOption<SalaryBenchmarkSortOrder>(
                  value: SalaryBenchmarkSortOrder.medianHighToLow,
                  label: 'Median: high to low',
                ),
                AppDropdownOption<SalaryBenchmarkSortOrder>(
                  value: SalaryBenchmarkSortOrder.medianLowToHigh,
                  label: 'Median: low to high',
                ),
                AppDropdownOption<SalaryBenchmarkSortOrder>(
                  value: SalaryBenchmarkSortOrder.roleAscending,
                  label: 'Benchmark role (A–Z)',
                ),
                AppDropdownOption<SalaryBenchmarkSortOrder>(
                  value: SalaryBenchmarkSortOrder.cityAscending,
                  label: 'Benchmark city (A–Z)',
                ),
              ],
              onChanged: (SalaryBenchmarkSortOrder? value) {
                if (value != null) {
                  setState(() => _benchmarkSort = value);
                }
              },
            ),
          ),
          AppSpacing.vGapSm,
          if (items.isEmpty)
            _EmptyFilterResult(
              key: const Key('benchmark-salary-empty'),
              message: 'No salary benchmarks match your search.',
              actionLabel: 'Clear benchmark filters',
              onAction: _resetBenchmarkListControls,
            )
          else
            for (int i = 0; i < items.length; i++) ...<Widget>[
              if (i > 0) AppSpacing.vGapXs,
              _BenchmarkListItemCard(
                key: Key('benchmark-item-${items[i].id}'),
                item: items[i],
                selected: items[i].role.id == _roleId &&
                    items[i].location.id == _locationId,
                titleColor: titleColor,
                bodyColor: bodyColor,
                accentColor: accentText,
                onTap: () => _applyBenchmarkItem(items[i]),
              ),
            ],
        ],
      ),
    );
  }

  bool _validateForm() {
    final FormState? form = _formKey.currentState;
    if (form == null) return false;
    final bool isValid = form.validate();
    form.save();
    return isValid;
  }

  void _runBenchmark() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_validateForm()) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Please fix the highlighted fields to run your benchmark.',
            ),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }

    final BenchmarkResult result = _currentResult;
    setState(() => _lastRunResult = result);
    widget.onBenchmarkSubmitted?.call(result);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Benchmark updated locally · ${result.position.label}.',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _handleSave(BenchmarkResult result) {
    if (!_validateForm()) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Enter a valid current salary before saving.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }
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
    if (!_validateForm()) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Enter a valid current salary before comparing offers.',
            ),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }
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

  void _openSalaryComparison() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_validateForm()) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Enter a valid current salary before comparing ranges.',
            ),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }
    if (widget.onOpenSalaryComparison != null) {
      widget.onOpenSalaryComparison!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SalaryComparisonScreen(
          initialSalary: _validPay,
          initialRole: _role,
          initialLocation: _location,
          initialExperience: _experience,
          initialCompanySize: _companySize,
        ),
      ),
    );
  }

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
          initialExperience: _experience,
          initialCompanySize: _companySize,
          initialReferenceSalary: _validPay,
        ),
      ),
    );
  }

  void _openBenchmarkDetail() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_validateForm()) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Enter a valid current salary before viewing benchmark details.',
            ),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }
    if (widget.onOpenBenchmarkDetail != null) {
      widget.onOpenBenchmarkDetail!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BenchmarkDetailScreen(
          initialRole: _role,
          initialLocation: _location,
          initialExperience: _experience,
          initialCompanySize: _companySize,
          initialPay: _validPay,
        ),
      ),
    );
  }

  void _openNegotiationTips() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (widget.onOpenNegotiationTips != null) {
      widget.onOpenNegotiationTips!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NegotiationTipsScreen(
          initialRole: _role,
          initialLocation: _location,
          initialExperience: _experience,
          initialCompanySize: _companySize,
          initialSalary: _validPay,
        ),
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
    final Color accentText = isDark ? AppColors.tealLight : AppColors.tealDark;

    final BenchmarkResult effectiveResult = _currentResult;
    final double effectivePay = _validPay;
    final String currency = effectiveResult.range.currency;
    final double diff = effectiveResult.differenceFromMedian;
    final double diffPercent = effectiveResult.differencePercent;
    final String diffSign = diff >= 0 ? '+' : '-';
    final List<NegotiationTip> tips = effectiveResult.tipsForRole().isNotEmpty
        ? effectiveResult.tipsForRole()
        : sampleNegotiationTips;
    final SalaryEntry? activePreset = _activePreset;
    final BenchmarkResult? lastRun = _lastRunResult;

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
              'Benchmark your current salary by job role, city, experience and '
              'company size using bundled offline sample data.',
              style: AppTypography.bodyMedium.copyWith(color: bodyColor),
            ),
            AppSpacing.vGapMd,

            // Searchable & sortable job roles (M22, local sample data)
            _buildRoleDirectorySection(
              titleColor: titleColor,
              bodyColor: bodyColor,
              accentText: accentText,
            ),
            AppSpacing.vGapMd,

            // Searchable & sortable salary benchmark list (M22)
            _buildBenchmarkListSection(
              titleColor: titleColor,
              bodyColor: bodyColor,
              accentText: accentText,
            ),
            AppSpacing.vGapMd,

            // Sample data presets (bundled sampleSalaryEntries)
            AppCard.outlined(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Sample data presets',
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    'Tap an offline sample to fill all five fields at once.',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapSm,
                  for (int i = 0;
                      i < sampleSalaryEntries.length;
                      i++) ...<Widget>[
                    if (i > 0) AppSpacing.vGapXs,
                    _SamplePresetCard(
                      key: Key(
                        'benchmark-preset-${sampleSalaryEntries[i].id}',
                      ),
                      entry: sampleSalaryEntries[i],
                      selected: activePreset?.id == sampleSalaryEntries[i].id,
                      titleColor: titleColor,
                      bodyColor: bodyColor,
                      accentColor: accentText,
                      onTap: () => _applyPreset(sampleSalaryEntries[i]),
                    ),
                  ],
                ],
              ),
            ),
            AppSpacing.vGapMd,

            // Validated five-field benchmarking form
            KeyedSubtree(
              key: const Key('benchmark-form'),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xxs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            alignment: WrapAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'Your details',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleMedium.copyWith(
                                  color: titleColor,
                                ),
                              ),
                              AppButton.text(
                                key: const Key('benchmark-reset-button'),
                                label: 'Reset form',
                                isCompact: true,
                                onPressed: _resetForm,
                              ),
                            ],
                          ),
                          AppSpacing.vGapXs,

                          // 1. Job role
                          KeyedSubtree(
                            key: const Key('benchmark-role-dropdown'),
                            child: AppDropdownField<String>(
                              key: ValueKey<String>(
                                'benchmark-role-field-$_roleId',
                              ),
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

                          // 2. City
                          KeyedSubtree(
                            key: const Key('benchmark-location-dropdown'),
                            child: AppDropdownField<String>(
                              key: ValueKey<String>(
                                'benchmark-city-field-$_locationId',
                              ),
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

                          // 3. Experience
                          KeyedSubtree(
                            key: const Key('benchmark-experience-dropdown'),
                            child: AppDropdownField<int>(
                              key: ValueKey<String>(
                                'benchmark-experience-field-$_experienceMinYears',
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
                                  setState(
                                    () => _experienceMinYears = value,
                                  );
                                }
                              },
                            ),
                          ),
                          AppSpacing.vGapSm,

                          // 4. Company size
                          KeyedSubtree(
                            key: const Key('benchmark-size-dropdown'),
                            child: AppDropdownField<String>(
                              key: ValueKey<String>(
                                'benchmark-size-field-$_sizeId',
                              ),
                              label: 'Company size',
                              initialValue: _sizeId,
                              options: <AppDropdownOption<String>>[
                                for (final CompanySize size
                                    in sampleCompanySizes)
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
                          AppSpacing.vGapSm,

                          // 5. Current salary
                          AppTextField.currency(
                            key: const Key('benchmark-salary-field'),
                            controller: _payController,
                            label: 'Current annual salary',
                            hint:
                                'e.g. ${CurrencyFormatter.full(_defaultMedian, currency)}',
                            helperText:
                                'Required · Annual pay in $currency (local currency)',
                            suffixText: currency,
                            currencySymbol: CurrencyFormatter.symbolFor(
                              currency,
                            ),
                            validator: BenchmarkFormValidators.currentSalary,
                            onChanged: _onPayChanged,
                            onSubmitted: (_) => _runBenchmark(),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.vGapMd,
                    AppButton.primary(
                      key: const Key('benchmark-submit-button'),
                      label: 'Run benchmark',
                      icon: Icons.analytics_outlined,
                      isExpanded: true,
                      onPressed: _runBenchmark,
                    ),
                    AppSpacing.vGapXs,
                    Text(
                      lastRun == null
                          ? 'Preview updates live · tap Run benchmark to validate and lock in'
                          : 'Last run: ${lastRun.position.label} · ${_ordinal(lastRun.percentile.round())} percentile (offline sample)',
                      key: const Key('benchmark-form-status'),
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(color: bodyColor),
                    ),
                  ],
                ),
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
                    valueColor: diff.abs() < 1 ? titleColor : accentText,
                    labelColor: bodyColor,
                  ),
                  Divider(
                    height: AppSpacing.lg,
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  _KeyValueLine(
                    label: 'Estimated rank',
                    value:
                        '${_ordinal(effectiveResult.percentile.round())} percentile',
                    valueColor: titleColor,
                    labelColor: bodyColor,
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    'Based on ${effectiveResult.sampleSize} local sample records · '
                    'currency $currency (offline FX 1 USD = ₹84, £1 ≈ ₹105).',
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
              key: const Key('benchmark-salary-ranges-button'),
              label: 'Salary vs market ranges',
              isExpanded: true,
              onPressed: _openSalaryComparison,
            ),
            AppSpacing.vGapSm,
            AppButton.outlined(
              key: const Key('benchmark-detail-button'),
              label: 'Detailed benchmark',
              isExpanded: true,
              onPressed: _openBenchmarkDetail,
            ),
            AppSpacing.vGapSm,
            AppButton.outlined(
              key: const Key('benchmark-salary-distribution-button'),
              label: 'Salary distribution chart',
              isExpanded: true,
              onPressed: _openSalaryDistribution,
            ),
            AppSpacing.vGapSm,
            AppButton.outlined(
              key: const Key('benchmark-save-button'),
              label: _savedSnapshots == 0
                  ? 'Save snapshot'
                  : 'Saved ($_savedSnapshots)',
              icon: Icons.bookmark_outline_rounded,
              isExpanded: true,
              onPressed: () => _handleSave(_currentResult),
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
            AppSpacing.vGapSm,
            AppButton.outlined(
              key: const Key('benchmark-open-negotiation-tips-button'),
              label: 'Open guide',
              icon: Icons.menu_book_outlined,
              isExpanded: true,
              onPressed: _openNegotiationTips,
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

class _SamplePresetCard extends StatelessWidget {
  const _SamplePresetCard({
    super.key,
    required this.entry,
    required this.selected,
    required this.titleColor,
    required this.bodyColor,
    required this.accentColor,
    required this.onTap,
  });

  final SalaryEntry entry;
  final bool selected;
  final Color titleColor;
  final Color bodyColor;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: selected ? AppCardVariant.accent : AppCardVariant.outlined,
      onTap: onTap,
      semanticLabel: 'Use sample ${entry.role.title} in ${entry.location.city}',
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  '${entry.role.title} · ${entry.location.city}',
                  style: AppTypography.titleSmall.copyWith(color: titleColor),
                ),
              ),
              if (selected) ...<Widget>[
                AppSpacing.hGapXs,
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: accentColor,
                ),
              ],
            ],
          ),
          AppSpacing.vGapXxs,
          Text(
            '${entry.experience.displayName} · ${entry.companySize.label}',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Current salary: ${CurrencyFormatter.full(entry.baseSalary, entry.currency)} (${entry.currency})',
            style: AppTypography.labelMedium.copyWith(color: accentColor),
          ),
          if (entry.notes.isNotEmpty) ...<Widget>[
            AppSpacing.vGapXxs,
            Text(
              entry.notes,
              style: AppTypography.bodySmall.copyWith(color: bodyColor),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoleDirectoryItemCard extends StatelessWidget {
  const _RoleDirectoryItemCard({
    super.key,
    required this.role,
    required this.referenceRange,
    required this.cityName,
    required this.selected,
    required this.titleColor,
    required this.bodyColor,
    required this.accentColor,
    required this.onTap,
  });

  final JobRole role;
  final SalaryRange referenceRange;
  final String cityName;
  final bool selected;
  final Color titleColor;
  final Color bodyColor;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: selected ? AppCardVariant.accent : AppCardVariant.outlined,
      onTap: onTap,
      semanticLabel: 'Select role ${role.title}',
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  role.title,
                  style: AppTypography.titleSmall.copyWith(color: titleColor),
                ),
              ),
              if (selected) ...<Widget>[
                AppSpacing.hGapXs,
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: accentColor,
                ),
              ],
            ],
          ),
          AppSpacing.vGapXxs,
          Text(
            '${role.family} · ${role.level}',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Median in $cityName: ${CurrencyFormatter.full(referenceRange.median, referenceRange.currency)}',
            style: AppTypography.labelMedium.copyWith(color: accentColor),
          ),
        ],
      ),
    );
  }
}

class _BenchmarkListItemCard extends StatelessWidget {
  const _BenchmarkListItemCard({
    super.key,
    required this.item,
    required this.selected,
    required this.titleColor,
    required this.bodyColor,
    required this.accentColor,
    required this.onTap,
  });

  final SalaryBenchmarkItem item;
  final bool selected;
  final Color titleColor;
  final Color bodyColor;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String currency = item.range.currency;
    return AppCard(
      variant: selected ? AppCardVariant.accent : AppCardVariant.outlined,
      onTap: onTap,
      semanticLabel: 'Benchmark ${item.role.title} in ${item.location.city}',
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  '${item.role.title} · ${item.location.city}',
                  style: AppTypography.titleSmall.copyWith(color: titleColor),
                ),
              ),
              if (selected) ...<Widget>[
                AppSpacing.hGapXs,
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: accentColor,
                ),
              ],
            ],
          ),
          AppSpacing.vGapXxs,
          Text(
            '${item.location.country} · ${item.experience.displayName} · $currency',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Median ${CurrencyFormatter.full(item.range.median, currency)} · '
            'Band ${CurrencyFormatter.compact(item.range.min, currency)}–${CurrencyFormatter.compact(item.range.max, currency)}',
            style: AppTypography.labelMedium.copyWith(color: accentColor),
          ),
        ],
      ),
    );
  }
}

class _EmptyFilterResult extends StatelessWidget {
  const _EmptyFilterResult({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return AppCard.outlined(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            message,
            style: AppTypography.bodyMedium.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXs,
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton.text(
              label: actionLabel,
              isCompact: true,
              onPressed: onAction,
            ),
          ),
        ],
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
