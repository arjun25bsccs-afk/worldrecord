import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../widgets/widgets.dart';
import 'salary_comparison_screen.dart';

/// Compare tab: side-by-side comparison of two compensation packages.
///
/// Each offer has its own role, location (which sets native currency) and
/// base/bonus/equity inputs. Totals are normalized into a selectable display
/// currency using illustrative offline FX rates. Screen state is preserved
/// when switching tabs via the shell's `IndexedStack`.
class CompareScreen extends StatefulWidget {
  const CompareScreen({
    super.key,
    this.scrollController,
    this.initialOfferA,
    this.initialOfferB,
    this.initialDisplayCurrency = 'INR',
    this.onBenchmarkLoaded,
    this.onOpenSalaryComparison,
  });

  final ScrollController? scrollController;

  /// Defaults to [sampleFlutterEntry] (Bengaluru INR package).
  final SalaryEntry? initialOfferA;

  /// Defaults to a higher-paying local sample offer in Bengaluru INR.
  final SalaryEntry? initialOfferB;

  final String initialDisplayCurrency;

  /// Notified when the user taps `Open role benchmarks` (optional hook).
  final VoidCallback? onBenchmarkLoaded;

  /// Optional override for opening M12's salary comparison screen. Defaults
  /// to pushing `SalaryComparisonScreen` pre-filled with Offer A's salary,
  /// role and location.
  final VoidCallback? onOpenSalaryComparison;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late final _OfferDraft _offerA;
  late final _OfferDraft _offerB;
  late String _displayCurrency = MarketBenchmark.supportedCurrencies.contains(
    widget.initialDisplayCurrency.toUpperCase(),
  )
      ? widget.initialDisplayCurrency.toUpperCase()
      : 'INR';

  @override
  void initState() {
    super.initState();
    final SalaryEntry a = widget.initialOfferA ?? sampleFlutterEntry;
    final SalaryEntry b = widget.initialOfferB ??
        sampleFlutterEntry.copyWith(
          id: 'offer-b',
          baseSalary: 1800000,
          bonus: 200000,
          equity: 150000,
          notes: 'Sample competing offer.',
        );
    _offerA = _OfferDraft.fromEntry(a);
    _offerB = _OfferDraft.fromEntry(b);
  }

  @override
  void dispose() {
    _offerA.dispose();
    _offerB.dispose();
    super.dispose();
  }

  void _onFieldChanged(
    _OfferDraft draft,
    _OfferPart part,
    String raw,
  ) {
    final String text = raw.trim().replaceAll(',', '');
    final double? parsed = text.isEmpty ? 0.0 : double.tryParse(text);
    setState(() {
      switch (part) {
        case _OfferPart.base:
          if (parsed == null || parsed < 0 || !parsed.isFinite) {
            draft.baseError = 'Enter a valid amount (0 or more)';
          } else {
            draft.base = parsed;
            draft.baseError = null;
          }
        case _OfferPart.bonus:
          if (parsed == null || parsed < 0 || !parsed.isFinite) {
            draft.bonusError = 'Enter a valid amount (0 or more)';
          } else {
            draft.bonus = parsed;
            draft.bonusError = null;
          }
        case _OfferPart.equity:
          if (parsed == null || parsed < 0 || !parsed.isFinite) {
            draft.equityError = 'Enter a valid amount (0 or more)';
          } else {
            draft.equity = parsed;
            draft.equityError = null;
          }
      }
    });
  }

  void _onRoleChanged(_OfferDraft draft, String? roleId) {
    if (roleId == null) return;
    final JobRole next = sampleJobRoles.firstWhere(
      (JobRole r) => r.id == roleId,
      orElse: () => sampleFlutterRole,
    );
    setState(() => draft.role = next);
  }

  void _onLocationChanged(_OfferDraft draft, String? locationId) {
    if (locationId == null) return;
    final Location next = sampleLocations.firstWhere(
      (Location l) => l.id == locationId,
      orElse: () => sampleBengaluru,
    );
    final String fromCurrency = draft.currency;
    final String toCurrency = MarketBenchmark.currencyForLocation(next);

    setState(() {
      if (fromCurrency != toCurrency) {
        draft.base = MarketBenchmark.convert(
          draft.base,
          fromCurrency,
          toCurrency,
        ).roundToDouble();
        draft.bonus = MarketBenchmark.convert(
          draft.bonus,
          fromCurrency,
          toCurrency,
        ).roundToDouble();
        draft.equity = MarketBenchmark.convert(
          draft.equity,
          fromCurrency,
          toCurrency,
        ).roundToDouble();
        draft.baseController.text = draft.base.toStringAsFixed(0);
        draft.bonusController.text = draft.bonus.toStringAsFixed(0);
        draft.equityController.text = draft.equity.toStringAsFixed(0);
        draft.baseError = null;
        draft.bonusError = null;
        draft.equityError = null;
      }
      draft.location = next;
    });
  }

  void _swapOffers() {
    setState(() {
      final _OfferSnapshot temp = _offerA.snapshot();
      _offerA.applySnapshot(_offerB.snapshot());
      _offerB.applySnapshot(temp);
    });
  }

  Widget _buildOfferCard({
    required String tag,
    required String title,
    required _OfferDraft draft,
    required bool isDark,
    required Color titleColor,
  }) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            tag,
            style: AppTypography.labelSmall.copyWith(
              color: isDark ? AppColors.tealLight : AppColors.tealDark,
            ),
          ),
          AppSpacing.vGapXxs,
          Text(
            title,
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapMd,
          KeyedSubtree(
            key: Key('compare-$tag-role'),
            child: AppDropdownField<String>(
              key: ValueKey<String>('compare-$tag-role-${draft.role.id}'),
              label: 'Job role',
              initialValue: draft.role.id,
              options: <AppDropdownOption<String>>[
                for (final JobRole role in sampleJobRoles)
                  AppDropdownOption<String>(
                    value: role.id,
                    label: role.title,
                  ),
              ],
              onChanged: (String? value) => _onRoleChanged(draft, value),
            ),
          ),
          AppSpacing.vGapSm,
          KeyedSubtree(
            key: Key('compare-$tag-location'),
            child: AppDropdownField<String>(
              key: ValueKey<String>(
                'compare-$tag-location-${draft.location.id}',
              ),
              label: 'Location',
              initialValue: draft.location.id,
              options: <AppDropdownOption<String>>[
                for (final Location location in sampleLocations)
                  AppDropdownOption<String>(
                    value: location.id,
                    label: location.city,
                  ),
              ],
              onChanged: (String? value) => _onLocationChanged(draft, value),
            ),
          ),
          AppSpacing.vGapSm,
          AppTextField.currency(
            key: Key('compare-$tag-base'),
            controller: draft.baseController,
            label: 'Base salary (${draft.currency})',
            currencySymbol: CurrencyFormatter.symbolFor(draft.currency),
            errorText: draft.baseError,
            textInputAction: TextInputAction.next,
            onChanged: (String raw) =>
                _onFieldChanged(draft, _OfferPart.base, raw),
            onSubmitted: (String raw) {
              _onFieldChanged(draft, _OfferPart.base, raw);
              FocusScope.of(context).nextFocus();
            },
          ),
          AppSpacing.vGapSm,
          AppTextField.currency(
            key: Key('compare-$tag-bonus'),
            controller: draft.bonusController,
            label: 'Bonus (${draft.currency})',
            currencySymbol: CurrencyFormatter.symbolFor(draft.currency),
            errorText: draft.bonusError,
            textInputAction: TextInputAction.next,
            onChanged: (String raw) =>
                _onFieldChanged(draft, _OfferPart.bonus, raw),
            onSubmitted: (String raw) {
              _onFieldChanged(draft, _OfferPart.bonus, raw);
              FocusScope.of(context).nextFocus();
            },
          ),
          AppSpacing.vGapSm,
          AppTextField.currency(
            key: Key('compare-$tag-equity'),
            controller: draft.equityController,
            label: 'Annual equity (${draft.currency})',
            currencySymbol: CurrencyFormatter.symbolFor(draft.currency),
            errorText: draft.equityError,
            onChanged: (String raw) =>
                _onFieldChanged(draft, _OfferPart.equity, raw),
            onSubmitted: (String raw) =>
                _onFieldChanged(draft, _OfferPart.equity, raw),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketCard({
    required String title,
    required _OfferDraft draft,
    required bool isDark,
    required Color titleColor,
    required Color bodyColor,
  }) {
    final SalaryRange range = MarketBenchmark.rangeFor(
      role: draft.role,
      location: draft.location,
    );
    final double total = draft.totalCompensation;
    final double percent =
        range.median > 0 ? ((total - range.median) / range.median) * 100 : 0;
    final BenchmarkPosition position =
        BenchmarkPosition.fromDifferencePercent(percent);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            '${draft.role.title} · ${draft.location.city} (${draft.currency})',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: AppSpacing.chipPadding,
              decoration: BoxDecoration(
                color:
                    isDark ? AppColors.darkSurfaceElevated : AppColors.tealSoft,
                borderRadius: AppRadii.radiusPill,
              ),
              child: Text(
                '${position.label} · ${percent >= 0 ? '+' : ''}${percent.toStringAsFixed(1)}%',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(
                  color: isDark ? AppColors.tealLight : AppColors.tealDark,
                ),
              ),
            ),
          ),
          AppSpacing.vGapMd,
          SalaryRangeBar(
            range: range,
            markerValue: total,
          ),
        ],
      ),
    );
  }

  void _openSalaryComparison() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (widget.onOpenSalaryComparison != null) {
      widget.onOpenSalaryComparison!();
      return;
    }
    final double pay =
        _offerA.base > 0 ? _offerA.base : _offerA.totalCompensation;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SalaryComparisonScreen(
          initialSalary: pay,
          initialRole: _offerA.role,
          initialLocation: _offerA.location,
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

    final String currency = _displayCurrency;

    double inDisplay(double amount, String fromCurrency) =>
        MarketBenchmark.convert(amount, fromCurrency, currency);

    final double aTotal =
        inDisplay(_offerA.totalCompensation, _offerA.currency);
    final double bTotal =
        inDisplay(_offerB.totalCompensation, _offerB.currency);
    final double diff = bTotal - aTotal;
    final double absDiff = diff.abs();
    final bool isTie = absDiff < 1;

    final String winnerText = isTie
        ? 'Offers are tied'
        : (diff > 0 ? 'Offer B leads' : 'Offer A leads');
    final double pctVsA = aTotal > 0 ? (absDiff / aTotal) * 100 : 0;

    final double aMedian = inDisplay(
      MarketBenchmark.rangeFor(
        role: _offerA.role,
        location: _offerA.location,
      ).median,
      _offerA.currency,
    );
    final double bMedian = inDisplay(
      MarketBenchmark.rangeFor(
        role: _offerB.role,
        location: _offerB.location,
      ).median,
      _offerB.currency,
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        controller: widget.scrollController,
        key: const Key('compare-scroll'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Compare two packages',
              style: AppTypography.headlineSmall.copyWith(color: titleColor),
            ),
            AppSpacing.vGapXxs,
            Text(
              'Edit base, bonus and equity to compare total compensation side by side.',
              style: AppTypography.bodyMedium.copyWith(color: bodyColor),
            ),
            AppSpacing.vGapMd,
            AppButton.outlined(
              key: const Key('compare-salary-ranges-button'),
              label: 'Compare salary vs market ranges',
              isExpanded: true,
              onPressed: _openSalaryComparison,
            ),
            AppSpacing.vGapMd,

            // Display currency selector
            AppCard.outlined(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppDropdownField<String>(
                    key: const Key('compare-currency-dropdown'),
                    label: 'Display totals in',
                    initialValue: currency,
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
                        setState(() => _displayCurrency = value);
                      }
                    },
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    MarketBenchmark.fxSummary,
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,

            // Comparison summary hero
            AppCard.hero(
              key: const Key('compare-summary-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    winnerText,
                    key: const Key('compare-winner-label'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.tealLight,
                    ),
                  ),
                  AppSpacing.vGapXs,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      CurrencyFormatter.full(absDiff, currency),
                      key: const Key('compare-difference-amount'),
                      maxLines: 1,
                      style: AppTypography.amountLarge.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    isTie
                        ? 'Both packages total the same in $currency'
                        : '${pctVsA.toStringAsFixed(1)}% ${diff > 0 ? 'more' : 'less'} than ${diff > 0 ? 'Offer A' : 'Offer B'} · $currency',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondaryOnDark,
                    ),
                  ),
                  AppSpacing.vGapMd,
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _HeroTotalTile(
                          label: 'Offer A',
                          value: CurrencyFormatter.compact(aTotal, currency),
                        ),
                      ),
                      AppSpacing.hGapSm,
                      Expanded(
                        child: _HeroTotalTile(
                          label: 'Offer B',
                          value: CurrencyFormatter.compact(bTotal, currency),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,
            AppButton.outlined(
              key: const Key('compare-swap-button'),
              label: 'Swap offers',
              icon: Icons.swap_horiz_rounded,
              isExpanded: true,
              onPressed: _swapOffers,
            ),
            AppSpacing.vGapLg,

            // Offer editors
            _buildOfferCard(
              tag: 'a',
              title: 'Offer A',
              draft: _offerA,
              isDark: isDark,
              titleColor: titleColor,
            ),
            AppSpacing.vGapMd,
            _buildOfferCard(
              tag: 'b',
              title: 'Offer B',
              draft: _offerB,
              isDark: isDark,
              titleColor: titleColor,
            ),
            AppSpacing.vGapLg,

            // Breakdown table (compact currency keeps narrow screens clean)
            AppCard(
              key: const Key('compare-breakdown-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Breakdown ($currency)',
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapSm,
                  _CompareTableRow(
                    label: 'Component',
                    aValue: 'Offer A',
                    bValue: 'Offer B',
                    labelColor: bodyColor,
                    valueColor: bodyColor,
                    isHeader: true,
                  ),
                  Divider(
                    height: AppSpacing.lg,
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  _CompareTableRow(
                    label: 'Base',
                    aValue: CurrencyFormatter.compact(
                      inDisplay(_offerA.base, _offerA.currency),
                      currency,
                    ),
                    bValue: CurrencyFormatter.compact(
                      inDisplay(_offerB.base, _offerB.currency),
                      currency,
                    ),
                    labelColor: bodyColor,
                    valueColor: titleColor,
                  ),
                  AppSpacing.vGapSm,
                  _CompareTableRow(
                    label: 'Bonus',
                    aValue: CurrencyFormatter.compact(
                      inDisplay(_offerA.bonus, _offerA.currency),
                      currency,
                    ),
                    bValue: CurrencyFormatter.compact(
                      inDisplay(_offerB.bonus, _offerB.currency),
                      currency,
                    ),
                    labelColor: bodyColor,
                    valueColor: titleColor,
                  ),
                  AppSpacing.vGapSm,
                  _CompareTableRow(
                    label: 'Equity',
                    aValue: CurrencyFormatter.compact(
                      inDisplay(_offerA.equity, _offerA.currency),
                      currency,
                    ),
                    bValue: CurrencyFormatter.compact(
                      inDisplay(_offerB.equity, _offerB.currency),
                      currency,
                    ),
                    labelColor: bodyColor,
                    valueColor: titleColor,
                  ),
                  Divider(
                    height: AppSpacing.lg,
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  _CompareTableRow(
                    label: 'Total',
                    aValue: CurrencyFormatter.compact(aTotal, currency),
                    bValue: CurrencyFormatter.compact(bTotal, currency),
                    labelColor: titleColor,
                    valueColor: titleColor,
                    isEmphasized: true,
                  ),
                  AppSpacing.vGapSm,
                  _CompareTableRow(
                    label: 'Median',
                    aValue: CurrencyFormatter.compact(aMedian, currency),
                    bValue: CurrencyFormatter.compact(bMedian, currency),
                    labelColor: bodyColor,
                    valueColor: accentText,
                  ),
                ],
              ),
            ),
            AppSpacing.vGapLg,

            // Native-currency market context for each offer
            _buildMarketCard(
              title: 'Offer A vs market',
              draft: _offerA,
              isDark: isDark,
              titleColor: titleColor,
              bodyColor: bodyColor,
            ),
            AppSpacing.vGapMd,
            _buildMarketCard(
              title: 'Offer B vs market',
              draft: _offerB,
              isDark: isDark,
              titleColor: titleColor,
              bodyColor: bodyColor,
            ),
            AppSpacing.vGapMd,
          ],
        ),
      ),
    );
  }
}

enum _OfferPart { base, bonus, equity }

class _OfferSnapshot {
  const _OfferSnapshot({
    required this.role,
    required this.location,
    required this.base,
    required this.bonus,
    required this.equity,
  });

  final JobRole role;
  final Location location;
  final double base;
  final double bonus;
  final double equity;
}

class _OfferDraft {
  _OfferDraft.fromEntry(SalaryEntry entry)
      : role = entry.role,
        location = entry.location,
        base = entry.baseSalary,
        bonus = entry.bonus,
        equity = entry.equity,
        baseController =
            TextEditingController(text: entry.baseSalary.round().toString()),
        bonusController =
            TextEditingController(text: entry.bonus.round().toString()),
        equityController =
            TextEditingController(text: entry.equity.round().toString());

  JobRole role;
  Location location;
  double base;
  double bonus;
  double equity;
  final TextEditingController baseController;
  final TextEditingController bonusController;
  final TextEditingController equityController;
  String? baseError;
  String? bonusError;
  String? equityError;

  String get currency => MarketBenchmark.currencyForLocation(location);
  double get totalCompensation => base + bonus + equity;

  _OfferSnapshot snapshot() => _OfferSnapshot(
        role: role,
        location: location,
        base: base,
        bonus: bonus,
        equity: equity,
      );

  void applySnapshot(_OfferSnapshot snap) {
    role = snap.role;
    location = snap.location;
    base = snap.base;
    bonus = snap.bonus;
    equity = snap.equity;
    baseController.text = snap.base.round().toString();
    bonusController.text = snap.bonus.round().toString();
    equityController.text = snap.equity.round().toString();
    baseError = null;
    bonusError = null;
    equityError = null;
  }

  void dispose() {
    baseController.dispose();
    bonusController.dispose();
    equityController.dispose();
  }
}

class _HeroTotalTile extends StatelessWidget {
  const _HeroTotalTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardPaddingCompact,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.08),
        borderRadius: AppRadii.radiusMd,
        border: Border.all(color: AppColors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondaryOnDark,
            ),
          ),
          AppSpacing.vGapXxs,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: AppTypography.amountSmall.copyWith(
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompareTableRow extends StatelessWidget {
  const _CompareTableRow({
    required this.label,
    required this.aValue,
    required this.bValue,
    required this.labelColor,
    required this.valueColor,
    this.isHeader = false,
    this.isEmphasized = false,
  });

  final String label;
  final String aValue;
  final String bValue;
  final Color labelColor;
  final Color valueColor;
  final bool isHeader;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = isHeader || isEmphasized
        ? AppTypography.titleSmall.copyWith(color: valueColor)
        : AppTypography.bodyMedium.copyWith(color: valueColor);

    return Row(
      children: <Widget>[
        Expanded(
          flex: 5,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (isHeader || isEmphasized
                    ? AppTypography.titleSmall
                    : AppTypography.bodyMedium)
                .copyWith(color: labelColor),
          ),
        ),
        AppSpacing.hGapXs,
        Expanded(
          flex: 4,
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                aValue,
                maxLines: 1,
                softWrap: false,
                style: style,
              ),
            ),
          ),
        ),
        AppSpacing.hGapXs,
        Expanded(
          flex: 4,
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                bValue,
                maxLines: 1,
                softWrap: false,
                style: style,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
