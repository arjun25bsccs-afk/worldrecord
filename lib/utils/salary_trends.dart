import 'dart:math' as math;

import '../models/models.dart';
import 'currency_formatter.dart';
import 'market_benchmark.dart';

/// Breakdown dimension for comparing salary changes over time (M14).
enum SalaryTrendDimension {
  experience(
      'Experience levels', 'Experience', 'Salary changes by experience level'),
  role('Job roles', 'Role', 'Salary changes by job role'),
  city('Cities', 'City', 'Salary changes by city');

  const SalaryTrendDimension(this.label, this.shortLabel, this.chartTitle);

  /// Full selector label (`Experience levels`, `Job roles`, `Cities`).
  final String label;

  /// Compact label used in captions (`Experience`, `Role`, `City`).
  final String shortLabel;

  /// Human-readable chart card heading.
  final String chartTitle;
}

/// How values on a multi-series salary trend line chart are expressed.
enum TrendLineValueMode {
  level('Pay levels'),
  percentChange('Change %');

  const TrendLineValueMode(this.label);

  final String label;
}

/// Shared signed formatting helpers for salary trend values and deltas.
abstract final class SalaryTrendFormat {
  /// Signed percentage with one decimal, e.g. `+8.6%` or `-2.4%`.
  static String percent(double value) {
    final double safe = value.isFinite ? value : 0;
    final String sign = safe > 0 ? '+' : '';
    return '$sign${safe.toStringAsFixed(1)}%';
  }

  /// Compact integer percentage for narrow chart axis gutters (`+14%`, `0%`).
  static String percentAxisTick(double value) {
    final double safe = value.isFinite ? value : 0;
    if (safe.abs() < 0.5) return '0%';
    return '${safe > 0 ? '+' : ''}${safe.round()}%';
  }

  /// Signed full currency amount, e.g. `+₹1,20,000` or `-₹25,000`.
  static String signedFullAmount(double amount, String currencyCode) {
    final double safe = amount.isFinite ? amount : 0;
    return '${safe > 0 ? '+' : ''}${CurrencyFormatter.full(safe, currencyCode)}';
  }
}

/// One group's median salary time series plus period-change summary metrics.
///
/// All points in [points] are expressed in [currency]; [nativeCurrency] records
/// the underlying market currency before offline FX conversion (when any).
class SalaryTrendSeries {
  factory SalaryTrendSeries({
    required String id,
    required String label,
    required List<SalaryTrendPoint> points,
    String? shortLabel,
    String currency = 'INR',
    String? nativeCurrency,
    double annualRatePercent = 0,
    int sampleSize = 0,
  }) {
    final String code = currency.toUpperCase();
    final List<SalaryTrendPoint> clean = <SalaryTrendPoint>[
      for (final SalaryTrendPoint p in points)
        SalaryTrendPoint(
          label: p.label,
          median: p.median.isFinite ? math.max(0.0, p.median) : 0.0,
        ),
    ];
    return SalaryTrendSeries._(
      id: id,
      label: label,
      shortLabel: shortLabel,
      points: List<SalaryTrendPoint>.unmodifiable(clean),
      currency: code,
      nativeCurrency: (nativeCurrency ?? code).toUpperCase(),
      annualRatePercent: annualRatePercent.isFinite ? annualRatePercent : 0.0,
      sampleSize: math.max(0, sampleSize),
    );
  }

  const SalaryTrendSeries._({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.points,
    required this.currency,
    required this.nativeCurrency,
    required this.annualRatePercent,
    required this.sampleSize,
  });

  final String id;
  final String label;
  final String? shortLabel;
  final List<SalaryTrendPoint> points;

  /// Currency of every point median in [points].
  final String currency;

  /// Currency of the market before offline FX conversion.
  final String nativeCurrency;

  /// Illustrative annual growth assumption (in percent, e.g. `8.03`) used to
  /// synthesize the sample series — descriptive metadata, not a promise.
  final double annualRatePercent;
  final int sampleSize;

  /// Compact label for legends and narrow axes.
  String get axisLabel =>
      (shortLabel != null && shortLabel!.isNotEmpty) ? shortLabel! : label;

  bool get isEmpty => points.isEmpty;
  int get pointCount => points.length;

  double get startMedian => isEmpty ? 0 : points.first.median;
  double get endMedian => isEmpty ? 0 : points.last.median;
  double get changeAmount => endMedian - startMedian;
  double get changePercent => MarketBenchmark.changePercent(points);

  double get minMedian => isEmpty
      ? 0
      : points.map((SalaryTrendPoint p) => p.median).reduce(math.min);

  double get maxMedian => isEmpty
      ? 0
      : points.map((SalaryTrendPoint p) => p.median).reduce(math.max);

  bool get wasConverted =>
      nativeCurrency.toUpperCase() != currency.toUpperCase();

  /// Point median at [index] (clamped to valid range; `0` when empty).
  double valueAt(int index) {
    if (isEmpty) return 0;
    final int safeIndex = index.clamp(0, points.length - 1);
    return points[safeIndex].median;
  }

  double changeAmountAt(int index) => valueAt(index) - startMedian;

  /// Percentage change relative to this series' first point at [index].
  double percentChangeAt(int index) {
    if (isEmpty || startMedian <= 0) return 0;
    final double pct = (changeAmountAt(index) / startMedian) * 100;
    return pct.isFinite ? pct : 0;
  }

  double valueFor(int index, TrendLineValueMode mode) => switch (mode) {
        TrendLineValueMode.level => valueAt(index),
        TrendLineValueMode.percentChange => percentChangeAt(index),
      };

  /// Compact value label for index/detail strips in the active mode.
  String summaryAt(int index, {required bool percentMode}) => percentMode
      ? SalaryTrendFormat.percent(percentChangeAt(index))
      : CurrencyFormatter.compact(valueAt(index), currency);

  String get semanticSummary =>
      '$label: start ${CurrencyFormatter.full(startMedian, currency)}, '
      'current ${CurrencyFormatter.full(endMedian, currency)}, '
      'change ${SalaryTrendFormat.signedFullAmount(changeAmount, currency)} '
      '(${SalaryTrendFormat.percent(changePercent)})';
}

/// Linear y-axis window with clamped fractional mapping and even ticks.
class TrendAxisRange {
  factory TrendAxisRange({required double min, required double max}) {
    final double lo = min.isFinite ? min : 0;
    final double hi =
        (max.isFinite && max > lo) ? max : lo + math.max(1.0, lo.abs() * 0.05);
    return TrendAxisRange._(min: lo, max: hi);
  }

  const TrendAxisRange._({required this.min, required this.max});

  final double min;
  final double max;

  double get span => max - min;

  /// Fractional position of [value] inside `[min, max]`, clamped to `0..1`.
  double fraction(double value) {
    if (!value.isFinite || span <= 0) return 0;
    return ((value - min) / span).clamp(0.0, 1.0);
  }

  double valueAtFraction(double fraction) =>
      min + span * fraction.clamp(0.0, 1.0);

  /// [count] evenly spaced tick values ordered from `max` (top) to `min`.
  List<double> ticks([int count = 5]) {
    if (count <= 1) return <double>[min];
    return <double>[
      for (int i = 0; i < count; i++) valueAtFraction(1 - i / (count - 1)),
    ];
  }

  /// Builds a padded axis window around [values].
  ///
  /// - [includeZero] pulls the window to include `0` (useful for `%` change).
  /// - [floorAtZero] keeps the lower bound non-negative (salary levels).
  static TrendAxisRange fromValues(
    Iterable<double> values, {
    bool includeZero = false,
    bool floorAtZero = false,
    double paddingRatio = 0.12,
  }) {
    final List<double> finite =
        values.where((double v) => v.isFinite).toList(growable: false);
    if (finite.isEmpty) {
      return TrendAxisRange(min: 0, max: 1);
    }
    final double dataMin = finite.reduce(math.min);
    final double dataMax = finite.reduce(math.max);
    final double lower = includeZero ? math.min(0.0, dataMin) : dataMin;
    final double upper = includeZero ? math.max(0.0, dataMax) : dataMax;
    final double rawSpan = upper - lower;
    final double pad = rawSpan > 1e-9
        ? rawSpan * paddingRatio.clamp(0.0, 1.0)
        : (upper.abs() * 0.05 + 0.5);
    double lo = lower - pad;
    double hi = upper + pad;
    if (floorAtZero || (includeZero && dataMin >= 0)) {
      lo = math.max(0.0, lo);
    }
    if (hi <= lo) hi = lo + math.max(1.0, lo.abs() * 0.1);
    return TrendAxisRange(min: lo, max: hi);
  }
}

/// Ordered set of [SalaryTrendSeries] sharing one dimension, horizon and
/// display currency, plus cross-group summary metrics.
class SalaryTrendComparisonDataset {
  SalaryTrendComparisonDataset({
    required this.dimension,
    required String currency,
    required int months,
    required List<SalaryTrendSeries> groups,
  })  : currency = currency.toUpperCase(),
        months = SalaryTrendData.normalizeMonths(months),
        groups = List<SalaryTrendSeries>.unmodifiable(groups);

  final SalaryTrendDimension dimension;
  final String currency;
  final int months;
  final List<SalaryTrendSeries> groups;

  bool get isEmpty => groups.isEmpty || pointCount == 0;

  int get pointCount => groups.fold<int>(
        0,
        (int maxSoFar, SalaryTrendSeries g) => math.max(maxSoFar, g.pointCount),
      );

  /// Shared x-axis period labels taken from the first non-empty group.
  List<String> get labels {
    for (final SalaryTrendSeries g in groups) {
      if (!g.isEmpty) {
        return <String>[for (final SalaryTrendPoint p in g.points) p.label];
      }
    }
    return const <String>[];
  }

  String get periodLabel => MarketBenchmark.periodLabel(months);

  /// Mean of per-group period percentage changes across all groups.
  double get averageChangePercent => groups.isEmpty
      ? 0
      : groups.fold<double>(
            0,
            (double sum, SalaryTrendSeries g) => sum + g.changePercent,
          ) /
          groups.length;

  /// Highest period `%` change group (first in sample order on ties).
  SalaryTrendSeries? get fastestGrowing {
    if (groups.isEmpty) return null;
    SalaryTrendSeries best = groups.first;
    for (final SalaryTrendSeries g in groups.skip(1)) {
      if (g.changePercent > best.changePercent) best = g;
    }
    return best;
  }

  /// Lowest period `%` change group (first in sample order on ties).
  SalaryTrendSeries? get slowestGrowing {
    if (groups.isEmpty) return null;
    SalaryTrendSeries lowest = groups.first;
    for (final SalaryTrendSeries g in groups.skip(1)) {
      if (g.changePercent < lowest.changePercent) lowest = g;
    }
    return lowest;
  }

  bool get hasMixedCurrencies =>
      groups.any((SalaryTrendSeries g) => g.wasConverted);

  TrendAxisRange axisRangeFor(
    List<SalaryTrendSeries> visibleGroups,
    TrendLineValueMode mode,
  ) =>
      SalaryTrendData.axisRangeFor(groups: visibleGroups, mode: mode);
}

/// Offline sample dataset builders for M14 salary trends across experience
/// levels, job roles and cities.
///
/// Built solely from bundled `sample_data.dart` lists and deterministic
/// `MarketBenchmark` range/trend math. Currency conversion uses fixed offline
/// rates (`MarketBenchmark.convert`); no network calls are ever made.
abstract final class SalaryTrendData {
  static int normalizeMonths(int months) {
    if (months <= 6) return 6;
    if (months <= 12) return 12;
    return 36;
  }

  /// Illustrative annual growth delta for an experience band relative to the
  /// mid-career (`3–5 years`) baseline.
  ///
  /// Sample narrative: entry-level bands step up faster in percentage terms off
  /// a smaller base (`+2.8pp`), mid-career matches the role baseline (`0pp`),
  /// and senior/lead bands compound slower in percent off larger bases
  /// (`-1.0pp` and `-1.8pp`).
  static double experienceGrowthDelta(ExperienceRange experience) {
    if (experience.minYears <= 0) return 0.028;
    if (experience.minYears <= 3) return 0.0;
    if (experience.minYears <= 6) return -0.010;
    return -0.018;
  }

  /// Converts every point median from [fromCurrency] to [toCurrency] using
  /// fixed offline FX, preserving period labels. Because linear FX scaling
  /// preserves ratios, each point's `%` change relative to start is invariant.
  static List<SalaryTrendPoint> convertSeries(
    List<SalaryTrendPoint> points,
    String fromCurrency,
    String toCurrency,
  ) {
    final String from = fromCurrency.toUpperCase();
    final String to = toCurrency.toUpperCase();
    if (from == to) return List<SalaryTrendPoint>.unmodifiable(points);
    return List<SalaryTrendPoint>.unmodifiable(<SalaryTrendPoint>[
      for (final SalaryTrendPoint p in points)
        SalaryTrendPoint(
          label: p.label,
          median: MarketBenchmark.convert(p.median, from, to),
        ),
    ]);
  }

  static SalaryTrendComparisonDataset datasetFor({
    required SalaryTrendDimension dimension,
    JobRole role = sampleFlutterRole,
    Location location = sampleBengaluru,
    ExperienceRange experience = sampleMidExperience,
    CompanySize companySize = sampleLarge,
    int months = 12,
    String? currencyCode,
  }) {
    final int normalizedMonths = normalizeMonths(months);
    final String targetCurrency =
        (currencyCode ?? MarketBenchmark.currencyForLocation(location))
            .toUpperCase();
    final List<SalaryTrendSeries> groups = <SalaryTrendSeries>[];

    switch (dimension) {
      case SalaryTrendDimension.experience:
        final String nativeCurrency =
            MarketBenchmark.currencyForLocation(location);
        final double baseAnnual =
            MarketBenchmark.annualGrowthFor(role: role, location: location);
        for (final ExperienceRange exp in sampleExperienceRanges) {
          final double annualRate = baseAnnual + experienceGrowthDelta(exp);
          final List<SalaryTrendPoint> nativePoints =
              MarketBenchmark.trendSeries(
            role: role,
            location: location,
            months: normalizedMonths,
            experience: exp,
            companySize: companySize,
            annualRateOverride: annualRate,
            phaseKey: 'experience-${exp.minYears}|${location.id}',
          );
          final int samples = MarketBenchmark.rangeFor(
            role: role,
            location: location,
            experience: exp,
            companySize: companySize,
          ).sampleSize;
          groups.add(
            SalaryTrendSeries(
              id: 'exp-${exp.minYears}',
              label: exp.displayName,
              shortLabel: _experienceShortLabel(exp),
              points:
                  convertSeries(nativePoints, nativeCurrency, targetCurrency),
              currency: targetCurrency,
              nativeCurrency: nativeCurrency,
              annualRatePercent: annualRate * 100,
              sampleSize: samples,
            ),
          );
        }
      case SalaryTrendDimension.role:
        final String nativeCurrency =
            MarketBenchmark.currencyForLocation(location);
        for (final JobRole r in sampleJobRoles) {
          final List<SalaryTrendPoint> nativePoints =
              MarketBenchmark.trendSeries(
            role: r,
            location: location,
            months: normalizedMonths,
            experience: experience,
            companySize: companySize,
          );
          final int samples = MarketBenchmark.rangeFor(
            role: r,
            location: location,
            experience: experience,
            companySize: companySize,
          ).sampleSize;
          groups.add(
            SalaryTrendSeries(
              id: r.id,
              label: r.title,
              shortLabel: _roleShortLabel(r),
              points:
                  convertSeries(nativePoints, nativeCurrency, targetCurrency),
              currency: targetCurrency,
              nativeCurrency: nativeCurrency,
              annualRatePercent:
                  MarketBenchmark.annualGrowthFor(role: r, location: location) *
                      100,
              sampleSize: samples,
            ),
          );
        }
      case SalaryTrendDimension.city:
        for (final Location loc in sampleLocations) {
          final String nativeCurrency =
              MarketBenchmark.currencyForLocation(loc);
          final List<SalaryTrendPoint> nativePoints =
              MarketBenchmark.trendSeries(
            role: role,
            location: loc,
            months: normalizedMonths,
            experience: experience,
            companySize: companySize,
          );
          final int samples = MarketBenchmark.rangeFor(
            role: role,
            location: loc,
            experience: experience,
            companySize: companySize,
          ).sampleSize;
          groups.add(
            SalaryTrendSeries(
              id: loc.id,
              label: loc.city,
              shortLabel: loc.city,
              points:
                  convertSeries(nativePoints, nativeCurrency, targetCurrency),
              currency: targetCurrency,
              nativeCurrency: nativeCurrency,
              annualRatePercent:
                  MarketBenchmark.annualGrowthFor(role: role, location: loc) *
                      100,
              sampleSize: samples,
            ),
          );
        }
    }

    return SalaryTrendComparisonDataset(
      dimension: dimension,
      currency: targetCurrency,
      months: normalizedMonths,
      groups: groups,
    );
  }

  /// Default M14 demonstration dataset: Flutter Developer in Bengaluru across
  /// experience levels over 12 months (INR, 4 groups).
  static SalaryTrendComparisonDataset defaultDataset() => datasetFor(
        dimension: SalaryTrendDimension.experience,
      );

  /// Computes a shared y-axis window for the supplied [groups] in [mode].
  static TrendAxisRange axisRangeFor({
    required List<SalaryTrendSeries> groups,
    required TrendLineValueMode mode,
  }) {
    final List<double> values = <double>[
      for (final SalaryTrendSeries group in groups)
        for (int i = 0; i < group.pointCount; i++) group.valueFor(i, mode),
    ];
    return switch (mode) {
      TrendLineValueMode.level => TrendAxisRange.fromValues(
          values,
          floorAtZero: true,
          paddingRatio: 0.14,
        ),
      TrendLineValueMode.percentChange => TrendAxisRange.fromValues(
          values,
          includeZero: true,
          paddingRatio: 0.15,
        ),
    };
  }

  static String _experienceShortLabel(ExperienceRange exp) {
    if (exp.minYears >= 11 || exp.maxYears >= 30) return '${exp.minYears}+y';
    return '${exp.minYears}–${exp.maxYears}y';
  }

  static String _roleShortLabel(JobRole role) {
    switch (role.id) {
      case 'role-flutter':
        return 'Flutter';
      case 'role-backend':
        return 'Backend';
      case 'role-designer':
        return 'Design';
      default:
        return role.title.split(' ').first;
    }
  }
}
