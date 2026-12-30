import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/anonymous_submission.dart';
import '../utils/benchmark_form_validators.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../widgets/widgets.dart';

/// Anonymous salary submission screen (M15).
///
/// Collects job role, city, experience range, company size and salary
/// information (base salary, optional bonus, currency and pay period) in a
/// validated [Form], explains how anonymity works, and stores demonstration
/// submissions **locally only** in an in-memory [AnonymousSubmissionStore].
///
/// Privacy invariants by construction:
/// - No name, email, phone number, employer name or free-text note field exists.
/// - No network calls, uploads, sync or emails — entries never leave app memory.
/// - Entries are kept separate from bundled market sample medians and clear
///   when the store is cleared or the app restarts.
///
/// Pass [embedded] as true to render only the scrollable body inside an
/// existing shell `Scaffold`; otherwise renders its own `Scaffold` with an
/// [AppTopBar]. This screen is never a sixth bottom-nav destination.
class AnonymousSalarySubmissionScreen extends StatefulWidget {
  const AnonymousSalarySubmissionScreen({
    super.key,
    this.scrollController,
    this.embedded = false,
    this.store,
    this.initialRole,
    this.initialLocation,
    this.initialExperience,
    this.initialCompanySize,
    this.initialSalary,
    this.initialBonus,
    this.initialCurrencyCode,
    this.initialPeriod = SalaryPeriod.yearly,
    this.onSubmitted,
  });

  final ScrollController? scrollController;

  /// When true, omits the outer `Scaffold` and `AppTopBar` for embedding inside
  /// an existing shell scaffold.
  final bool embedded;

  /// Optional store to read from and append to. Defaults to a fresh
  /// session-local store owned by this screen instance (so separate screens
  /// never leak state into one another unless a store is explicitly shared).
  final AnonymousSubmissionStore? store;

  /// Optional initial segment pre-fills. Null leaves that dropdown unselected
  /// with its required-selection validator active.
  final JobRole? initialRole;
  final Location? initialLocation;
  final ExperienceRange? initialExperience;
  final CompanySize? initialCompanySize;

  final double? initialSalary;
  final double? initialBonus;
  final String? initialCurrencyCode;
  final SalaryPeriod initialPeriod;

  /// Notified after a valid submission is stored locally (in addition to
  /// updating the on-screen local entries list).
  final ValueChanged<AnonymousSalarySubmission>? onSubmitted;

  @override
  State<AnonymousSalarySubmissionScreen> createState() =>
      _AnonymousSalarySubmissionScreenState();
}

class _AnonymousSalarySubmissionScreenState
    extends State<AnonymousSalarySubmissionScreen> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _bonusController = TextEditingController();
  final FocusNode _salaryFocusNode = FocusNode();
  final FocusNode _bonusFocusNode = FocusNode();

  late final AnonymousSubmissionStore _store =
      widget.store ?? AnonymousSubmissionStore();

  String? _roleId;
  String? _locationId;
  int? _experienceMinYears;
  String? _sizeId;
  late String _currencyCode = _resolveInitialCurrency();
  late SalaryPeriod _period = _resolveInitialPeriod(widget.initialPeriod);
  bool _currencyManuallySet = false;

  AnonymousSalarySubmission? _lastSaved;
  String _formStatus =
      'All five core fields are required. Entries are stored only on this device.';

  @override
  void initState() {
    super.initState();
    _roleId = sampleJobRoles.any((JobRole r) => r.id == widget.initialRole?.id)
        ? widget.initialRole!.id
        : null;
    _locationId =
        sampleLocations.any((Location l) => l.id == widget.initialLocation?.id)
            ? widget.initialLocation!.id
            : null;
    _experienceMinYears = sampleExperienceRanges.any(
      (ExperienceRange e) => e.minYears == widget.initialExperience?.minYears,
    )
        ? widget.initialExperience!.minYears
        : null;
    _sizeId = sampleCompanySizes
            .any((CompanySize s) => s.id == widget.initialCompanySize?.id)
        ? widget.initialCompanySize!.id
        : null;

    final double? salary = widget.initialSalary;
    if (salary != null &&
        salary.isFinite &&
        salary > 0 &&
        salary < BenchmarkFormValidators.maxSalaryAmount) {
      _salaryController.text = salary.round().toString();
    }
    final double? bonus = widget.initialBonus;
    if (bonus != null &&
        bonus.isFinite &&
        bonus > 0 &&
        bonus < BenchmarkFormValidators.maxSalaryAmount) {
      _bonusController.text = bonus.round().toString();
    }

    final String? explicitCode =
        widget.initialCurrencyCode?.trim().toUpperCase();
    _currencyManuallySet = explicitCode != null &&
        MarketBenchmark.supportedCurrencies.contains(explicitCode);
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _bonusController.dispose();
    _salaryFocusNode.dispose();
    _bonusFocusNode.dispose();
    super.dispose();
  }

  String _resolveInitialCurrency() {
    final String? explicit = widget.initialCurrencyCode?.trim().toUpperCase();
    if (explicit != null &&
        MarketBenchmark.supportedCurrencies.contains(explicit)) {
      return explicit;
    }
    final Location? loc = widget.initialLocation;
    if (loc != null && sampleLocations.any((Location l) => l.id == loc.id)) {
      final String code = MarketBenchmark.currencyForLocation(loc);
      if (MarketBenchmark.supportedCurrencies.contains(code)) return code;
    }
    return 'INR';
  }

  static SalaryPeriod _resolveInitialPeriod(SalaryPeriod period) =>
      AnonymousSubmissionValidators.supportedPeriods.contains(period)
          ? period
          : SalaryPeriod.yearly;

  JobRole? get _role {
    for (final JobRole role in sampleJobRoles) {
      if (role.id == _roleId) return role;
    }
    return null;
  }

  Location? get _location {
    for (final Location location in sampleLocations) {
      if (location.id == _locationId) return location;
    }
    return null;
  }

  ExperienceRange? get _experience {
    for (final ExperienceRange exp in sampleExperienceRanges) {
      if (exp.minYears == _experienceMinYears) return exp;
    }
    return null;
  }

  CompanySize? get _companySize {
    for (final CompanySize size in sampleCompanySizes) {
      if (size.id == _sizeId) return size;
    }
    return null;
  }

  double get _marketMedianHint {
    final JobRole role = _role ?? sampleFlutterRole;
    final Location location = _location ?? sampleBengaluru;
    final ExperienceRange experience = _experience ?? sampleMidExperience;
    final CompanySize size = _companySize ?? sampleLarge;
    final double nativeMedian = MarketBenchmark.rangeFor(
      role: role,
      location: location,
      experience: experience,
      companySize: size,
    ).median;
    final String nativeCode = MarketBenchmark.currencyForLocation(location);
    final double inDisplayCurrency =
        MarketBenchmark.convert(nativeMedian, nativeCode, _currencyCode);
    return _period == SalaryPeriod.monthly
        ? inDisplayCurrency / 12.0
        : inDisplayCurrency;
  }

  void _onLocationChanged(String? value) {
    Location? next;
    for (final Location location in sampleLocations) {
      if (location.id == value) {
        next = location;
        break;
      }
    }
    if (next == null) {
      setState(() => _locationId = null);
      return;
    }

    final Location selectedLocation = next;
    final String nextCurrency =
        MarketBenchmark.currencyForLocation(selectedLocation);
    final bool canAutoConvert = !_currencyManuallySet &&
        AnonymousSubmissionValidators.currency(nextCurrency) == null &&
        nextCurrency != _currencyCode;

    setState(() {
      _locationId = selectedLocation.id;
      if (canAutoConvert) {
        final String oldCurrency = _currencyCode;
        _currencyCode = nextCurrency;
        final String salaryText = _salaryController.text;
        if (BenchmarkFormValidators.isValidSalary(salaryText)) {
          final double parsed =
              BenchmarkFormValidators.parseSalary(salaryText)!;
          _salaryController.text = MarketBenchmark.convert(
            parsed,
            oldCurrency,
            nextCurrency,
          ).round().toString();
        }
        final String bonusText = _bonusController.text;
        if (bonusText.trim().isNotEmpty &&
            BenchmarkFormValidators.isValidSalary(bonusText)) {
          final double parsedBonus =
              BenchmarkFormValidators.parseSalary(bonusText)!;
          _bonusController.text = MarketBenchmark.convert(
            parsedBonus,
            oldCurrency,
            nextCurrency,
          ).round().toString();
        }
      }
    });
  }

  void _applyPreset(SalaryEntry preset) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _roleId = preset.role.id;
      _locationId = preset.location.id;
      _experienceMinYears = preset.experience.minYears;
      _sizeId = preset.companySize.id;
      _period = SalaryPeriod.yearly;
      _currencyCode = preset.currency.toUpperCase();
      _currencyManuallySet = false;
      _salaryController.text = preset.baseSalary.round().toString();
      _bonusController.text =
          preset.bonus > 0 ? preset.bonus.round().toString() : '';
      _formStatus =
          'Sample preset applied (offline sample data) · review and submit.';
    });
    _showSnackBar(
      'Sample filled: ${preset.role.title}, ${preset.location.city}.',
    );
  }

  void _resetForm() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _formKey = GlobalKey<FormState>();
      _roleId = null;
      _locationId = null;
      _experienceMinYears = null;
      _sizeId = null;
      _currencyCode = 'INR';
      _currencyManuallySet = false;
      _period = SalaryPeriod.yearly;
      _salaryController.clear();
      _bonusController.clear();
      _formStatus =
          'Form cleared. All entries previously saved stay in the local list below.';
    });
    _showSnackBar('Form reset · local saved entries were not deleted.');
  }

  bool _validateForm() {
    final FormState? form = _formKey.currentState;
    if (form == null) return false;
    final bool isValid = form.validate();
    form.save();
    return isValid;
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_validateForm()) {
      setState(() {
        _formStatus = 'Please fix the highlighted fields before submitting.';
      });
      _showSnackBar('Please fix the highlighted fields before submitting.');
      return;
    }

    final JobRole? role = _role;
    final Location? location = _location;
    final ExperienceRange? experience = _experience;
    final CompanySize? companySize = _companySize;
    final double? salary =
        BenchmarkFormValidators.parseSalary(_salaryController.text);
    if (role == null ||
        location == null ||
        experience == null ||
        companySize == null ||
        salary == null) {
      setState(() {
        _formStatus = 'Select all required fields and enter a valid salary.';
      });
      return;
    }

    final double bonus =
        BenchmarkFormValidators.parseSalary(_bonusController.text) ?? 0.0;

    final AnonymousSalarySubmission entry = _store.addSubmission(
      role: role,
      location: location,
      experience: experience,
      companySize: companySize,
      baseSalary: salary,
      bonus: bonus,
      currencyCode: _currencyCode,
      period: _period,
    );

    setState(() {
      _lastSaved = entry;
      _formStatus =
          'Saved locally · ${_store.count} demonstration ${_store.count == 1 ? 'entry' : 'entries'} in this session.';
    });
    widget.onSubmitted?.call(entry);
    _showSnackBar('Anonymous salary saved locally (nothing uploaded).');
  }

  void _removeEntry(String id) {
    FocusManager.instance.primaryFocus?.unfocus();
    final bool removed = _store.removeById(id);
    if (!removed) return;
    setState(() {
      if (_lastSaved?.id == id) _lastSaved = null;
      _formStatus =
          'Entry removed locally · ${_store.count} remaining in this session.';
    });
    _showSnackBar('Local entry removed.');
  }

  void _clearAll() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _store.clear();
      _lastSaved = null;
      _formStatus =
          'All local demonstration entries cleared from this session.';
    });
    _showSnackBar('All local demonstration entries cleared.');
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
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
              title: 'Anonymous submission',
              subtitle: 'Local demo entries only',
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
    final Color lineColor = isDark ? AppColors.darkBorder : AppColors.border;
    final List<AnonymousSalarySubmission> entries = _store.entries;

    return SingleChildScrollView(
      controller: widget.scrollController,
      key: const Key('anon-sub-scroll'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: KeyedSubtree(
        key: const Key('anon-sub-form'),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Share your salary anonymously',
                key: const Key('anon-sub-heading'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.headlineSmall.copyWith(color: titleColor),
              ),
              AppSpacing.vGapXxs,
              Text(
                'Contribute demonstration pay data by role, experience band, '
                'city and company size — without revealing who you are.',
                style: AppTypography.bodyMedium.copyWith(color: bodyColor),
              ),
              AppSpacing.vGapMd,

              // 1. Anonymous-submission explanation
              AppCard.accent(
                key: const Key('anon-sub-privacy-card'),
                padding: AppSpacing.cardPaddingCompact,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.shield_outlined,
                          size: 20,
                          color: accentText,
                        ),
                        AppSpacing.hGapXs,
                        Expanded(
                          child: Text(
                            'Why your submission stays anonymous',
                            key: const Key('anon-sub-privacy-title'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium.copyWith(
                              color: titleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vGapSm,
                    _privacyBullet(
                      Icons.person_off_outlined,
                      'No personal details: this form has no name, email, phone, '
                      'employer name or free-text note fields — only job role, '
                      'experience band, city, company size and salary.',
                      const Key('anon-sub-privacy-pii'),
                      accentText,
                      bodyColor,
                    ),
                    AppSpacing.vGapXs,
                    _privacyBullet(
                      Icons.phone_android_rounded,
                      'Stored locally only: demonstration entries stay in this '
                      'device\'s app memory for this session. They are never '
                      'uploaded, synced or emailed, and clear when the app restarts.',
                      const Key('anon-sub-privacy-local'),
                      accentText,
                      bodyColor,
                    ),
                    AppSpacing.vGapXs,
                    _privacyBullet(
                      Icons.dataset_outlined,
                      'Kept separate from benchmarks: local entries are listed '
                      'below and never overwrite bundled sample market medians.',
                      const Key('anon-sub-privacy-separate'),
                      accentText,
                      bodyColor,
                    ),
                  ],
                ),
              ),
              AppSpacing.vGapMd,

              // 2. Optional offline sample presets
              AppCard.outlined(
                key: const Key('anon-sub-presets-card'),
                padding: AppSpacing.cardPaddingCompact,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Sample presets (optional)',
                      style: AppTypography.titleMedium.copyWith(
                        color: titleColor,
                      ),
                    ),
                    AppSpacing.vGapXxs,
                    Text(
                      'Fill the form in one tap with bundled offline sample data.',
                      style: AppTypography.bodySmall.copyWith(color: bodyColor),
                    ),
                    AppSpacing.vGapSm,
                    for (int i = 0;
                        i < sampleSalaryEntries.length;
                        i++) ...<Widget>[
                      if (i > 0) AppSpacing.vGapXs,
                      AppCard(
                        key: Key(
                          'anon-sub-preset-${sampleSalaryEntries[i].id}',
                        ),
                        padding: AppSpacing.cardPaddingCompact,
                        onTap: () => _applyPreset(sampleSalaryEntries[i]),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              '${sampleSalaryEntries[i].role.title} · '
                              '${sampleSalaryEntries[i].location.city}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleSmall.copyWith(
                                color: titleColor,
                              ),
                            ),
                            AppSpacing.vGapXxs,
                            Text(
                              '${sampleSalaryEntries[i].experience.displayName} · '
                              '${sampleSalaryEntries[i].companySize.label}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall.copyWith(
                                color: bodyColor,
                              ),
                            ),
                            AppSpacing.vGapXxs,
                            Text(
                              'Base ${CurrencyFormatter.full(sampleSalaryEntries[i].baseSalary, sampleSalaryEntries[i].currency)}'
                              '${sampleSalaryEntries[i].bonus > 0 ? ' + ${CurrencyFormatter.compact(sampleSalaryEntries[i].bonus, sampleSalaryEntries[i].currency)} bonus' : ''}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMedium.copyWith(
                                color: accentText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              AppSpacing.vGapMd,

              // 3. Segment details (role, city, experience, company size)
              AppCard(
                key: const Key('anon-sub-details-card'),
                padding: AppSpacing.cardPaddingCompact,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Role, city & company',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium.copyWith(
                              color: titleColor,
                            ),
                          ),
                        ),
                        AppButton.text(
                          key: const Key('anon-sub-reset-button'),
                          label: 'Reset',
                          isCompact: true,
                          onPressed: _resetForm,
                        ),
                      ],
                    ),
                    AppSpacing.vGapXs,
                    KeyedSubtree(
                      key: const Key('anon-sub-role-dropdown'),
                      child: AppDropdownField<String>(
                        key: ValueKey<String>(
                            'anon-sub-role-${_roleId ?? 'none'}'),
                        label: 'Job role',
                        hint: 'Choose a job role',
                        initialValue: _roleId,
                        options: <AppDropdownOption<String>>[
                          for (final JobRole role in sampleJobRoles)
                            AppDropdownOption<String>(
                              value: role.id,
                              label: role.title,
                            ),
                        ],
                        validator: AnonymousSubmissionValidators.jobRole,
                        onChanged: (String? value) {
                          setState(() => _roleId = value);
                        },
                      ),
                    ),
                    AppSpacing.vGapSm,
                    KeyedSubtree(
                      key: const Key('anon-sub-city-dropdown'),
                      child: AppDropdownField<String>(
                        key: ValueKey<String>(
                          'anon-sub-city-${_locationId ?? 'none'}',
                        ),
                        label: 'City',
                        hint: 'Choose a city',
                        initialValue: _locationId,
                        options: <AppDropdownOption<String>>[
                          for (final Location location in sampleLocations)
                            AppDropdownOption<String>(
                              value: location.id,
                              label: location.city,
                            ),
                        ],
                        validator: AnonymousSubmissionValidators.city,
                        onChanged: _onLocationChanged,
                      ),
                    ),
                    AppSpacing.vGapSm,
                    KeyedSubtree(
                      key: const Key('anon-sub-experience-dropdown'),
                      child: AppDropdownField<int>(
                        key: ValueKey<String>(
                          'anon-sub-exp-${_experienceMinYears ?? 'none'}',
                        ),
                        label: 'Experience',
                        hint: 'Choose experience band',
                        initialValue: _experienceMinYears,
                        options: <AppDropdownOption<int>>[
                          for (final ExperienceRange exp
                              in sampleExperienceRanges)
                            AppDropdownOption<int>(
                              value: exp.minYears,
                              label: exp.displayName,
                            ),
                        ],
                        validator: AnonymousSubmissionValidators.experience,
                        onChanged: (int? value) {
                          setState(() => _experienceMinYears = value);
                        },
                      ),
                    ),
                    AppSpacing.vGapSm,
                    KeyedSubtree(
                      key: const Key('anon-sub-company-size-dropdown'),
                      child: AppDropdownField<String>(
                        key: ValueKey<String>(
                          'anon-sub-size-${_sizeId ?? 'none'}',
                        ),
                        label: 'Company size',
                        hint: 'Choose company size',
                        initialValue: _sizeId,
                        options: <AppDropdownOption<String>>[
                          for (final CompanySize size in sampleCompanySizes)
                            AppDropdownOption<String>(
                              value: size.id,
                              label: size.label,
                            ),
                        ],
                        validator: AnonymousSubmissionValidators.companySize,
                        onChanged: (String? value) {
                          setState(() => _sizeId = value);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.vGapMd,

              // 4. Salary information
              AppCard(
                key: const Key('anon-sub-salary-card'),
                padding: AppSpacing.cardPaddingCompact,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Salary information',
                      style: AppTypography.titleMedium.copyWith(
                        color: titleColor,
                      ),
                    ),
                    AppSpacing.vGapXxs,
                    Text(
                      'Gross pay figures only — no payslip uploads or company names.',
                      style: AppTypography.bodySmall.copyWith(color: bodyColor),
                    ),
                    AppSpacing.vGapSm,
                    KeyedSubtree(
                      key: const Key('anon-sub-currency-dropdown'),
                      child: AppDropdownField<String>(
                        key: ValueKey<String>(
                          'anon-sub-currency-$_currencyCode',
                        ),
                        label: 'Currency',
                        hint: 'Choose currency',
                        initialValue: _currencyCode,
                        options: <AppDropdownOption<String>>[
                          for (final String code
                              in MarketBenchmark.supportedCurrencies)
                            AppDropdownOption<String>(
                              value: code,
                              label: code,
                            ),
                        ],
                        validator: AnonymousSubmissionValidators.currency,
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() {
                              _currencyCode = value;
                              _currencyManuallySet = true;
                            });
                          }
                        },
                      ),
                    ),
                    AppSpacing.vGapSm,
                    KeyedSubtree(
                      key: const Key('anon-sub-period-dropdown'),
                      child: AppDropdownField<String>(
                        key: ValueKey<String>(
                          'anon-sub-period-${_period.value}',
                        ),
                        label: 'Pay period',
                        initialValue: _period.value,
                        options: const <AppDropdownOption<String>>[
                          AppDropdownOption<String>(
                            value: 'yearly',
                            label: 'Yearly (annual)',
                          ),
                          AppDropdownOption<String>(
                            value: 'monthly',
                            label: 'Monthly',
                          ),
                        ],
                        validator: (String? value) =>
                            AnonymousSubmissionValidators.period(
                          value == null ? null : SalaryPeriod.fromJson(value),
                        ),
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(
                              () => _period = SalaryPeriod.fromJson(value),
                            );
                          }
                        },
                      ),
                    ),
                    AppSpacing.vGapSm,
                    AppTextField.currency(
                      key: const Key('anon-sub-salary-field'),
                      controller: _salaryController,
                      label: 'Base salary',
                      hint:
                          'e.g. ${CurrencyFormatter.full(_marketMedianHint.roundToDouble(), _currencyCode)}',
                      helperText: _period == SalaryPeriod.monthly
                          ? 'Required · Monthly base pay in $_currencyCode'
                          : 'Required · Annual base pay in $_currencyCode',
                      currencySymbol: CurrencyFormatter.symbolFor(
                        _currencyCode,
                      ),
                      validator: AnonymousSubmissionValidators.salary,
                      focusNode: _salaryFocusNode,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _bonusFocusNode.requestFocus(),
                    ),
                    AppSpacing.vGapSm,
                    AppTextField.currency(
                      key: const Key('anon-sub-bonus-field'),
                      controller: _bonusController,
                      label: 'Bonus (optional)',
                      hint: '0',
                      helperText: _period == SalaryPeriod.monthly
                          ? 'Optional · Monthly bonus in $_currencyCode (blank = 0)'
                          : 'Optional · Annual bonus in $_currencyCode (blank = 0)',
                      currencySymbol: CurrencyFormatter.symbolFor(
                        _currencyCode,
                      ),
                      validator: AnonymousSubmissionValidators.bonus,
                      focusNode: _bonusFocusNode,
                      onChanged: (_) => setState(() {}),
                    ),
                    AppSpacing.vGapSm,
                    Container(
                      key: const Key('anon-sub-live-preview'),
                      padding: AppSpacing.cardPaddingCompact,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceElevated
                            : AppColors.surfaceSubtle,
                        borderRadius: AppRadii.radiusMd,
                        border: Border.all(color: lineColor),
                      ),
                      child: Text(
                        _previewText(),
                        key: const Key('anon-sub-preview-text'),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: titleColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.vGapMd,

              AppButton.primary(
                key: const Key('anon-sub-submit-button'),
                label: 'Submit salary',
                isExpanded: true,
                onPressed: _submit,
              ),
              AppSpacing.vGapXs,
              Text(
                'Saved on this device only · Never uploaded or emailed',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(color: bodyColor),
              ),
              AppSpacing.vGapXs,
              Text(
                _formStatus,
                key: const Key('anon-sub-form-status'),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: accentText,
                ),
              ),

              if (_lastSaved != null) ...<Widget>[
                AppSpacing.vGapMd,
                AppCard.hero(
                  key: const Key('anon-sub-success-card'),
                  padding: AppSpacing.cardPaddingCompact,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 20,
                            color: AppColors.tealLight,
                          ),
                          AppSpacing.hGapXs,
                          Expanded(
                            child: Text(
                              'Saved anonymously & locally',
                              key: const Key('anon-sub-success-title'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleMedium.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.vGapXs,
                      Text(
                        '${_lastSaved!.role.title} · ${_lastSaved!.location.city} · '
                        '${CurrencyFormatter.full(_lastSaved!.baseSalary, _lastSaved!.currency)} '
                        'per ${_lastSaved!.periodShortLabel}',
                        key: const Key('anon-sub-success-detail'),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondaryOnDark,
                        ),
                      ),
                      AppSpacing.vGapXxs,
                      Text(
                        'Local ID ${_lastSaved!.id} · No name, email or company stored',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.tealLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              AppSpacing.vGapLg,

              // 5. Session-local demonstration entries
              AppCard(
                key: const Key('anon-sub-local-card'),
                padding: AppSpacing.cardPaddingCompact,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Your local submissions',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium.copyWith(
                              color: titleColor,
                            ),
                          ),
                        ),
                        AppSpacing.hGapXs,
                        Container(
                          key: const Key('anon-sub-local-count-badge'),
                          padding: AppSpacing.chipPadding,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceElevated
                                : AppColors.tealSoft,
                            borderRadius: AppRadii.radiusPill,
                          ),
                          child: Text(
                            '${entries.length}',
                            key: const Key('anon-sub-local-count'),
                            style: AppTypography.labelMedium.copyWith(
                              color: accentText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vGapXxs,
                    Text(
                      'Demonstration entries held in local device memory for '
                      'this session only.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(color: bodyColor),
                    ),
                    AppSpacing.vGapSm,
                    if (entries.isEmpty)
                      Container(
                        key: const Key('anon-sub-local-empty'),
                        padding: AppSpacing.cardPaddingCompact,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.surfaceSubtle,
                          borderRadius: AppRadii.radiusMd,
                          border: Border.all(color: lineColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'No local entries yet',
                              style: AppTypography.labelLarge.copyWith(
                                color: titleColor,
                              ),
                            ),
                            AppSpacing.vGapXxs,
                            Text(
                              'Submit the form above or tap a sample preset. '
                              'Entries stay in this session and are never sent '
                              'to a server.',
                              style: AppTypography.bodySmall.copyWith(
                                color: bodyColor,
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...<Widget>[
                      for (int i = 0; i < entries.length; i++) ...<Widget>[
                        if (i > 0) AppSpacing.vGapXs,
                        _buildLocalEntryTile(
                          entries[i],
                          isDark,
                          titleColor,
                          bodyColor,
                          accentText,
                          lineColor,
                        ),
                      ],
                      AppSpacing.vGapSm,
                      AppButton.outlined(
                        key: const Key('anon-sub-clear-all-button'),
                        label: 'Clear all',
                        isExpanded: true,
                        onPressed: _clearAll,
                      ),
                    ],
                  ],
                ),
              ),
              AppSpacing.vGapMd,
            ],
          ),
        ),
      ),
    );
  }

  Widget _privacyBullet(
    IconData icon,
    String text,
    Key textKey,
    Color iconColor,
    Color textColor,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        AppSpacing.hGapXs,
        Expanded(
          child: Text(
            text,
            key: textKey,
            style: AppTypography.bodySmall.copyWith(color: textColor),
          ),
        ),
      ],
    );
  }

  String _previewText() {
    final double? base = BenchmarkFormValidators.parseSalary(
      _salaryController.text,
    );
    final double? parsedBonus = BenchmarkFormValidators.parseSalary(
      _bonusController.text,
    );
    final double bonus = parsedBonus != null &&
            AnonymousSubmissionValidators.isValidBonus(
              _bonusController.text,
            )
        ? parsedBonus
        : 0.0;
    if (base == null ||
        !BenchmarkFormValidators.isValidSalary(_salaryController.text)) {
      return 'Live preview: enter a valid base salary to see total compensation.';
    }
    final double total = base + bonus;
    final double annualTotal = AnonymousSubmissionValidators.toAnnualAmount(
      total,
      _period,
    );
    if (_period == SalaryPeriod.monthly) {
      return 'Preview: ${CurrencyFormatter.full(total, _currencyCode)}/month '
          '(${CurrencyFormatter.full(annualTotal, _currencyCode)}/year) in $_currencyCode';
    }
    return 'Preview: ${CurrencyFormatter.full(total, _currencyCode)}/year '
        'total compensation in $_currencyCode';
  }

  Widget _buildLocalEntryTile(
    AnonymousSalarySubmission entry,
    bool isDark,
    Color titleColor,
    Color bodyColor,
    Color accentText,
    Color lineColor,
  ) {
    return Container(
      key: Key('anon-sub-entry-${entry.id}'),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.surfaceSubtle,
        borderRadius: AppRadii.radiusMd,
        border: Border.all(color: lineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  '${entry.role.title} · ${entry.location.city}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(color: titleColor),
                ),
              ),
              IconButton(
                key: Key('anon-sub-delete-${entry.id}'),
                tooltip: 'Remove local entry',
                onPressed: () => _removeEntry(entry.id),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: bodyColor,
                ),
              ),
            ],
          ),
          Text(
            '${entry.experience.displayName} · ${entry.companySize.label}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            '${CurrencyFormatter.full(entry.baseSalary, entry.currency)}'
            '/${entry.periodShortLabel}'
            '${entry.bonus > 0 ? ' + ${CurrencyFormatter.full(entry.bonus, entry.currency)} bonus' : ''}',
            key: Key('anon-sub-entry-pay-${entry.id}'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelMedium.copyWith(color: accentText),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Local ID ${entry.id} · Annualized '
            '${CurrencyFormatter.full(entry.annualTotalCompensation, entry.currency)}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(color: bodyColor),
          ),
        ],
      ),
    );
  }
}
