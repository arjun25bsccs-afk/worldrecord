import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/benchmark_form_validators.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../utils/negotiation_playbook.dart';
import '../utils/salary_comparison.dart';
import '../widgets/widgets.dart';

/// Negotiation tips screen (M16).
///
/// Displays bundled sample salary negotiation tips, segment market range
/// information and a preparation checklist using reusable cards from
/// `widgets/negotiation_guide_cards.dart` plus navy/teal/white theme tokens.
///
/// Offline-first: all figures come from `sample_data.dart` and deterministic
/// [MarketBenchmark] ranges converted with fixed offline FX. Saved tip IDs and
/// completed preparation step IDs live only in screen state for this session —
/// nothing is uploaded, synced, emailed or persisted to disk.
///
/// Pass [embedded] as true to render only the scrollable body inside an existing
/// shell `Scaffold`; otherwise renders its own `Scaffold` and [AppTopBar].
/// This screen is never a sixth bottom-nav destination.
class NegotiationTipsScreen extends StatefulWidget {
  const NegotiationTipsScreen({
    super.key,
    this.scrollController,
    this.embedded = false,
    this.initialRole = sampleFlutterRole,
    this.initialLocation = sampleBengaluru,
    this.initialExperience = sampleMidExperience,
    this.initialCompanySize = sampleLarge,
    this.initialSalary,
    this.initialCurrencyCode,
    this.initialCategory = NegotiationPlaybook.allCategory,
    this.initialRelevantOnly = false,
    this.initialSavedTipIds,
    this.onOpenBenchmark,
    this.onSavedTipsChanged,
  });

  final ScrollController? scrollController;

  /// When true, omits the outer `Scaffold` and `AppTopBar` for embedding inside
  /// an existing shell scaffold.
  final bool embedded;

  final JobRole initialRole;
  final Location initialLocation;
  final ExperienceRange initialExperience;
  final CompanySize initialCompanySize;

  /// Optional initial annual salary expressed in [initialCurrencyCode] (or the
  /// city's native currency when [initialCurrencyCode] is null). Invalid or
  /// omitted values default to the segment's sample median.
  final double? initialSalary;
  final String? initialCurrencyCode;

  /// Initial category filter: `'all'`, `'research'`, `'compensation'`,
  /// `'timing'` or `'saved'`.
  final String initialCategory;
  final bool initialRelevantOnly;
  final Set<String>? initialSavedTipIds;

  /// Optional handler for `Open full benchmark`. Defaults to popping the route.
  final VoidCallback? onOpenBenchmark;

  /// Notified with an unmodifiable snapshot whenever bookmarks change.
  final ValueChanged<Set<String>>? onSavedTipsChanged;

  @override
  State<NegotiationTipsScreen> createState() => _NegotiationTipsScreenState();
}

class _NegotiationTipsScreenState extends State<NegotiationTipsScreen> {
  final TextEditingController _salaryController = TextEditingController();
  final Set<String> _savedTipIds = <String>{};
  final Set<String> _donePrepIds = <String>{};

  late String _roleId;
  late String _locationId;
  late int _experienceMinYears;
  late String _sizeId;
  late String _currencyCode;
  late String _category;
  late bool _relevantOnly;
  late double _validPay;
  String? _salaryError;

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

    final String? requestedCurrency = widget.initialCurrencyCode?.toUpperCase();
    _currencyCode = requestedCurrency != null &&
            MarketBenchmark.supportedCurrencies.contains(requestedCurrency)
        ? requestedCurrency
        : MarketBenchmark.currencyForLocation(_location);

    final List<String> validCategories = <String>[
      ...NegotiationPlaybook.categories,
      NegotiationPlaybook.savedCategory,
    ];
    final String requestedCategory =
        widget.initialCategory.trim().toLowerCase();
    _category = validCategories.contains(requestedCategory)
        ? requestedCategory
        : NegotiationPlaybook.allCategory;
    _relevantOnly = widget.initialRelevantOnly;

    if (widget.initialSavedTipIds != null) {
      for (final NegotiationTip tip in sampleNegotiationTips) {
        if (widget.initialSavedTipIds!.contains(tip.id)) {
          _savedTipIds.add(tip.id);
        }
      }
    }

    final double initialMedian = NegotiationPlaybook.convertRange(
      MarketBenchmark.rangeFor(
        role: _role,
        location: _location,
        experience: _experience,
        companySize: _companySize,
      ),
      _currencyCode,
    ).median;
    final double? initialPay = widget.initialSalary;
    _validPay = (initialPay != null &&
            initialPay.isFinite &&
            initialPay > 0 &&
            initialPay < BenchmarkFormValidators.maxSalaryAmount)
        ? initialPay.roundToDouble()
        : initialMedian;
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
        orElse: () => sampleBengaluru,
      );

  ExperienceRange get _experience => sampleExperienceRanges.firstWhere(
        (ExperienceRange e) => e.minYears == _experienceMinYears,
        orElse: () => sampleMidExperience,
      );

  CompanySize get _companySize => sampleCompanySizes.firstWhere(
        (CompanySize s) => s.id == _sizeId,
        orElse: () => sampleLarge,
      );

  SalaryRange get _nativeRange => MarketBenchmark.rangeFor(
        role: _role,
        location: _location,
        experience: _experience,
        companySize: _companySize,
      );

  SalaryRange get _displayRange =>
      NegotiationPlaybook.convertRange(_nativeRange, _currencyCode);

  List<NegotiationTip> get _visibleTips => NegotiationPlaybook.filterTips(
        category: _category,
        relevantOnly: _relevantOnly,
        roleTitle: _role.title,
        savedIds: _savedTipIds,
      );

  void _onSalaryChanged(String raw) {
    final String? error = NegotiationPlaybook.validateSalary(raw);
    final double? parsed = NegotiationPlaybook.parseValidSalary(raw);
    setState(() {
      _salaryError = error;
      if (error == null && parsed != null) {
        _validPay = parsed;
      }
    });
  }

  void _setValidSalary(double amount) {
    final double safe =
        amount.isFinite && amount > 0 ? amount.roundToDouble() : 1;
    setState(() {
      _validPay = safe;
      _salaryError = null;
      _salaryController.text = safe.round().toString();
    });
  }

  void _onLocationChanged(String? id) {
    if (id == null || id == _locationId) return;
    final Location next = sampleLocations.firstWhere(
      (Location l) => l.id == id,
      orElse: () => sampleBengaluru,
    );
    final String nextCurrency = MarketBenchmark.currencyForLocation(next);

    setState(() {
      _locationId = next.id;
      if (nextCurrency != _currencyCode) {
        final double converted = MarketBenchmark.convert(
          _validPay,
          _currencyCode,
          nextCurrency,
        );
        _currencyCode = nextCurrency;
        _validPay = converted;
        _salaryError = null;
        _salaryController.text = _validPay.round().toString();
      }
    });
  }

  void _onCurrencyChanged(String? code) {
    if (code == null || code == _currencyCode) return;
    setState(() {
      final double converted = MarketBenchmark.convert(
        _validPay,
        _currencyCode,
        code,
      );
      _currencyCode = code;
      _validPay = converted.roundToDouble();
      _salaryError = null;
      _salaryController.text = _validPay.round().toString();
    });
  }

  void _applyBandPreset(MarketSalaryIndicator preset) {
    FocusManager.instance.primaryFocus?.unfocus();
    final SalaryRange range = _displayRange;
    final double nextPay = switch (preset) {
      MarketSalaryIndicator.belowMarket =>
        range.min > 10 ? (range.min * 0.8).roundToDouble() : 1,
      MarketSalaryIndicator.marketRange => range.median.roundToDouble(),
      MarketSalaryIndicator.aboveMarket => (range.max * 1.2).roundToDouble(),
    };
    _setValidSalary(nextPay);
  }

  void _toggleBookmark(String tipId) {
    setState(() {
      if (!_savedTipIds.remove(tipId)) {
        _savedTipIds.add(tipId);
      }
    });
    widget.onSavedTipsChanged?.call(Set<String>.unmodifiable(_savedTipIds));
  }

  void _togglePrepStep(String itemId) {
    setState(() {
      if (!_donePrepIds.remove(itemId)) {
        _donePrepIds.add(itemId);
      }
    });
  }

  void _resetPreparation() {
    setState(() => _donePrepIds.clear());
  }

  void _resetTipFilters() {
    setState(() {
      _category = NegotiationPlaybook.allCategory;
      _relevantOnly = false;
    });
  }

  List<Widget> _buildPreparationCards() {
    final List<Widget> cards = <Widget>[];
    for (int i = 0; i < sampleNegotiationPreparation.length; i++) {
      if (i > 0) cards.add(AppSpacing.vGapSm);
      final NegotiationPreparationItem prepItem =
          sampleNegotiationPreparation[i];
      cards.add(
        NegotiationPreparationCard(
          key: Key('neg-prep-card-${prepItem.id}'),
          item: prepItem,
          stepNumber: i + 1,
          isDone: _donePrepIds.contains(prepItem.id),
          onToggleDone: () => _togglePrepStep(prepItem.id),
        ),
      );
    }
    return cards;
  }

  List<Widget> _buildTipCards() {
    final List<NegotiationTip> tips = _visibleTips;
    final List<Widget> cards = <Widget>[];
    for (int i = 0; i < tips.length; i++) {
      if (i > 0) cards.add(AppSpacing.vGapSm);
      final NegotiationTip tip = tips[i];
      cards.add(
        NegotiationGuideTipCard(
          key: Key('neg-tip-card-${tip.id}'),
          tip: tip,
          isBookmarked: _savedTipIds.contains(tip.id),
          onBookmarkToggle: () => _toggleBookmark(tip.id),
          contextNote: NegotiationPlaybook.contextNoteForTip(
            tip: tip,
            role: _role,
            location: _location,
            nativeRange: _nativeRange,
          ),
        ),
      );
    }
    return cards;
  }

  void _openBenchmark() {
    if (widget.onOpenBenchmark != null) {
      widget.onOpenBenchmark!();
      return;
    }
    Navigator.of(context).maybePop();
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
              title: 'Negotiation guide',
              subtitle: 'Sample tips, pay bands & preparation',
            ),
      body: SafeArea(top: false, child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color accentColor = isDark ? AppColors.tealLight : AppColors.tealDark;

    final SalaryRange range = _displayRange;
    final List<NegotiationTip> visibleTips = _visibleTips;
    final int prepTotal = sampleNegotiationPreparation.length;
    final int prepDone = _donePrepIds.length;

    final List<Widget> filterChips = <Widget>[
      for (final String category in <String>[
        ...NegotiationPlaybook.categories,
        NegotiationPlaybook.savedCategory,
      ])
        ChoiceChip(
          key: Key('neg-filter-chip-$category'),
          label: Text(
            category == NegotiationPlaybook.savedCategory
                ? 'Saved (${_savedTipIds.length})'
                : NegotiationPlaybook.categoryLabel(category),
          ),
          selected: _category == category,
          onSelected: (bool selected) {
            if (!selected) return;
            setState(() => _category = category);
          },
          showCheckmark: false,
          backgroundColor: isDark ? AppColors.navyDark : AppColors.white,
          selectedColor:
              isDark ? AppColors.darkSurfaceElevated : AppColors.tealSoft,
          side: BorderSide(
            color: _category == category
                ? accentColor
                : (isDark ? AppColors.darkBorder : AppColors.border),
          ),
          labelStyle: AppTypography.labelMedium.copyWith(
            color: _category == category
                ? accentColor
                : (isDark ? AppColors.textSecondaryOnDark : AppColors.navy),
            fontWeight:
                _category == category ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
    ];

    return SingleChildScrollView(
      key: const Key('neg-scroll'),
      controller: widget.scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Hero overview ---------------------------------------------------
          AppCard.hero(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Negotiate with data',
                  style: AppTypography.headlineSmall.copyWith(
                    color: AppColors.white,
                  ),
                ),
                AppSpacing.vGapXs,
                Text(
                  'Sample salary negotiation tips, market range context and '
                  'preparation steps — 100% offline.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondaryOnDark,
                  ),
                ),
                AppSpacing.vGapSm,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    for (final String label in <String>[
                      '${sampleNegotiationTips.length} sample tips',
                      '$prepTotal prep steps',
                      'Local session only',
                    ])
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurfaceElevated,
                          borderRadius: AppRadii.radiusPill,
                        ),
                        child: Text(
                          label,
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.tealLight,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          AppSpacing.vGapLg,

          // Segment & market range information ------------------------------
          Text(
            'Market range for your segment',
            style: AppTypography.titleLarge.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXs,
          Text(
            'Filter the bundled market range by role, city, experience and '
            'company size to ground your negotiation ask.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          AppCard(
            key: const Key('neg-segment-card'),
            padding: AppSpacing.cardPaddingCompact,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                KeyedSubtree(
                  key: const Key('neg-role-dropdown'),
                  child: AppDropdownField<String>(
                    key: ValueKey<String>('neg-role-dd-$_roleId'),
                    label: 'Job role',
                    initialValue: _roleId,
                    prefixIcon: Icons.work_outline_rounded,
                    options: <AppDropdownOption<String>>[
                      for (final JobRole role in sampleJobRoles)
                        AppDropdownOption<String>(
                          value: role.id,
                          label: role.title,
                        ),
                    ],
                    onChanged: (String? value) {
                      if (value == null) return;
                      setState(() => _roleId = value);
                    },
                  ),
                ),
                AppSpacing.vGapSm,
                KeyedSubtree(
                  key: const Key('neg-city-dropdown'),
                  child: AppDropdownField<String>(
                    key: ValueKey<String>('neg-city-dd-$_locationId'),
                    label: 'City',
                    initialValue: _locationId,
                    prefixIcon: Icons.location_city_outlined,
                    options: <AppDropdownOption<String>>[
                      for (final Location location in sampleLocations)
                        AppDropdownOption<String>(
                          value: location.id,
                          label: location.city,
                        ),
                    ],
                    onChanged: _onLocationChanged,
                  ),
                ),
                AppSpacing.vGapSm,
                KeyedSubtree(
                  key: const Key('neg-experience-dropdown'),
                  child: AppDropdownField<int>(
                    key: ValueKey<String>('neg-exp-dd-$_experienceMinYears'),
                    label: 'Experience',
                    initialValue: _experienceMinYears,
                    prefixIcon: Icons.trending_up_rounded,
                    options: <AppDropdownOption<int>>[
                      for (final ExperienceRange exp in sampleExperienceRanges)
                        AppDropdownOption<int>(
                          value: exp.minYears,
                          label: exp.displayName,
                        ),
                    ],
                    onChanged: (int? value) {
                      if (value == null) return;
                      setState(() => _experienceMinYears = value);
                    },
                  ),
                ),
                AppSpacing.vGapSm,
                KeyedSubtree(
                  key: const Key('neg-size-dropdown'),
                  child: AppDropdownField<String>(
                    key: ValueKey<String>('neg-size-dd-$_sizeId'),
                    label: 'Company size',
                    initialValue: _sizeId,
                    prefixIcon: Icons.apartment_rounded,
                    options: <AppDropdownOption<String>>[
                      for (final CompanySize size in sampleCompanySizes)
                        AppDropdownOption<String>(
                          value: size.id,
                          label: size.label,
                        ),
                    ],
                    onChanged: (String? value) {
                      if (value == null) return;
                      setState(() => _sizeId = value);
                    },
                  ),
                ),
                AppSpacing.vGapSm,
                KeyedSubtree(
                  key: const Key('neg-currency-dropdown'),
                  child: AppDropdownField<String>(
                    key: ValueKey<String>('neg-currency-dd-$_currencyCode'),
                    label: 'Display currency',
                    initialValue: _currencyCode,
                    prefixIcon: Icons.currency_exchange_rounded,
                    options: <AppDropdownOption<String>>[
                      for (final String code
                          in MarketBenchmark.supportedCurrencies)
                        AppDropdownOption<String>(
                          value: code,
                          label: code,
                        ),
                    ],
                    onChanged: _onCurrencyChanged,
                  ),
                ),
                AppSpacing.vGapSm,
                AppTextField.currency(
                  key: const Key('neg-salary-field'),
                  controller: _salaryController,
                  label: 'Your annual salary / target',
                  currencySymbol: CurrencyFormatter.symbolFor(_currencyCode),
                  errorText: _salaryError,
                  helperText: _salaryError == null
                      ? 'Annual base in $_currencyCode for the range marker'
                      : null,
                  onChanged: _onSalaryChanged,
                ),
                AppSpacing.vGapXs,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    AppButton.outlined(
                      key: const Key('neg-preset-below'),
                      label: 'Below band',
                      isCompact: true,
                      onPressed: () => _applyBandPreset(
                        MarketSalaryIndicator.belowMarket,
                      ),
                    ),
                    AppButton.outlined(
                      key: const Key('neg-preset-median'),
                      label: 'At median',
                      isCompact: true,
                      onPressed: () => _applyBandPreset(
                        MarketSalaryIndicator.marketRange,
                      ),
                    ),
                    AppButton.outlined(
                      key: const Key('neg-preset-above'),
                      label: 'Above band',
                      isCompact: true,
                      onPressed: () => _applyBandPreset(
                        MarketSalaryIndicator.aboveMarket,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          AppSpacing.vGapSm,
          NegotiationMarketRangeCard(
            key: const Key('neg-market-range-card'),
            range: range,
            salary: _validPay,
            salaryLabel:
                _salaryError == null ? 'Your marker' : 'Last valid marker',
            segmentLabel: '${_role.title} · ${_location.city} · '
                '${_experience.displayName} · ${_companySize.label}',
          ),
          AppSpacing.vGapXl,

          // Preparation guidance --------------------------------------------
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Text(
                  'Preparation guidance',
                  style: AppTypography.titleLarge.copyWith(color: titleColor),
                ),
              ),
              if (prepDone > 0)
                AppButton.text(
                  key: const Key('neg-prep-reset-button'),
                  label: 'Reset',
                  isCompact: true,
                  onPressed: _resetPreparation,
                ),
            ],
          ),
          AppSpacing.vGapXs,
          Text(
            'Work through these steps before your conversation. Progress is '
            'kept only for this session.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          AppCard(
            key: const Key('neg-prep-progress-card'),
            padding: AppSpacing.cardPaddingCompact,
            variant: AppCardVariant.accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$prepDone of $prepTotal preparation steps complete',
                  style: AppTypography.titleSmall.copyWith(color: titleColor),
                ),
                AppSpacing.vGapSm,
                ClipRRect(
                  borderRadius: AppRadii.radiusPill,
                  child: LinearProgressIndicator(
                    key: const Key('neg-prep-progress-bar'),
                    value: prepTotal == 0 ? 0 : prepDone / prepTotal,
                    minHeight: 8,
                    backgroundColor:
                        isDark ? AppColors.navyDark : AppColors.white,
                    color: AppColors.teal,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.vGapSm,
          ..._buildPreparationCards(),
          AppSpacing.vGapXl,

          // Sample negotiation tips -----------------------------------------
          Text(
            'Sample negotiation tips',
            style: AppTypography.titleLarge.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXs,
          Text(
            'Showing ${visibleTips.length} of ${sampleNegotiationTips.length} '
            'bundled sample tips · bookmark favourites to keep them for this session.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          AppCard(
            padding: AppSpacing.cardPaddingCompact,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: filterChips,
                ),
                Divider(
                  height: AppSpacing.lg,
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
                SwitchListTile(
                  key: const Key('neg-role-relevant-switch'),
                  value: _relevantOnly,
                  onChanged: (bool value) {
                    setState(() => _relevantOnly = value);
                  },
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    'Only tips for ${_role.title}',
                    style: AppTypography.bodyMedium.copyWith(color: titleColor),
                  ),
                  subtitle: Text(
                    'Hide tips whose role tags do not match this role',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.vGapSm,
          if (visibleTips.isEmpty)
            AppCard(
              key: const Key('neg-tips-empty-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'No matching sample tips',
                    style:
                        AppTypography.titleMedium.copyWith(color: titleColor),
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    _category == NegotiationPlaybook.savedCategory
                        ? 'No bookmarked tips match the current filters yet. '
                            'Tap a bookmark icon on any tip to save it here.'
                        : 'No sample tips match the selected category and role '
                            'filter. Try showing all tips or turning off the role filter.',
                    style: AppTypography.bodyMedium.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapMd,
                  AppButton.outlined(
                    key: const Key('neg-reset-tips-filter-button'),
                    label: 'Reset filters',
                    icon: Icons.refresh_rounded,
                    isCompact: true,
                    onPressed: _resetTipFilters,
                  ),
                ],
              ),
            )
          else
            ..._buildTipCards(),
          AppSpacing.vGapLg,

          // Offline/privacy note + benchmark CTA ----------------------------
          AppCard.accent(
            padding: AppSpacing.cardPaddingCompact,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.shield_outlined, size: 20, color: accentColor),
                AppSpacing.hGapSm,
                Expanded(
                  child: Text(
                    'Offline & private by design: scripts, ranges and FX rates '
                    'are illustrative bundled sample values. Saved tips and '
                    'checklist ticks stay in this screen\'s memory for this '
                    'session only and are never uploaded, synced or emailed.',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.vGapSm,
          AppButton.primary(
            key: const Key('neg-open-benchmark-button'),
            label: 'Open benchmark',
            icon: Icons.bar_chart_rounded,
            isExpanded: true,
            onPressed: _openBenchmark,
          ),
          AppSpacing.vGapMd,
        ],
      ),
    );
  }
}
