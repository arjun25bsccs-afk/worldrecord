import 'dart:math' as math;

import '../models/models.dart';
import 'currency_formatter.dart';
import 'market_benchmark.dart';

/// The three salary statistics shown by M13 distribution charts.
enum SalaryDistributionMetric {
  minimum('Minimum', 'Min'),
  average('Average', 'Avg'),
  maximum('Maximum', 'Max');

  const SalaryDistributionMetric(this.label, this.shortLabel);

  /// Full display label (`Minimum`, `Average`, `Maximum`).
  final String label;

  /// Compact label for tight legends or axis captions.
  final String shortLabel;

  double valueIn(SalaryDistributionPoint point) {
    switch (this) {
      case SalaryDistributionMetric.minimum:
        return point.min;
      case SalaryDistributionMetric.average:
        return point.average;
      case SalaryDistributionMetric.maximum:
        return point.max;
    }
  }
}

/// Segment dimension varied to build a salary distribution comparison from
/// bundled sample data while holding the other segment filters constant.
enum SalaryDistributionDimension {
  experience('Experience levels', 'Experience'),
  companySize('Company sizes', 'Company size'),
  role('Job roles', 'Role'),
  city('Cities', 'City');

  const SalaryDistributionDimension(this.label, this.shortLabel);

  final String label;
  final String shortLabel;
}

/// One category's salary distribution summary (minimum, average and maximum).
///
/// Invariants are guaranteed by the factory constructor:
/// `0 <= min <= average <= max` (non-finite or negative inputs are clamped).
/// For points built from a `SalaryRange`, `average` is `SalaryRange.average`
/// (`(min + max) / 2`); callers may supply any custom average within bounds.
class SalaryDistributionPoint {
  factory SalaryDistributionPoint({
    required String id,
    required String label,
    required double min,
    required double average,
    required double max,
    String? shortLabel,
    String currency = 'INR',
    String? nativeCurrency,
    int sampleSize = 0,
  }) {
    final double lo = min.isFinite ? math.max(0.0, min) : 0.0;
    final double hi = max.isFinite ? math.max(lo, max) : lo;
    final double avg =
        average.isFinite ? average.clamp(lo, hi).toDouble() : (lo + hi) / 2;
    final String code = currency.toUpperCase();
    return SalaryDistributionPoint._(
      id: id,
      label: label,
      shortLabel: shortLabel,
      min: lo,
      average: avg,
      max: hi,
      currency: code,
      nativeCurrency: (nativeCurrency ?? code).toUpperCase(),
      sampleSize: math.max(0, sampleSize),
    );
  }

  const SalaryDistributionPoint._({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.min,
    required this.average,
    required this.max,
    required this.currency,
    required this.nativeCurrency,
    required this.sampleSize,
  });

  final String id;

  /// Full human-readable category label (e.g. `Startup (1–50)`).
  final String label;

  /// Optional compact axis label (e.g. `Startup`).
  final String? shortLabel;

  final double min;
  final double average;
  final double max;

  /// Currency in which [min], [average] and [max] are expressed.
  final String currency;

  /// Currency of the underlying market before offline FX conversion.
  final String nativeCurrency;
  final int sampleSize;

  /// Label suitable for narrow chart x-axes.
  String get axisLabel => shortLabel ?? label;

  bool get wasConverted =>
      nativeCurrency.toUpperCase() != currency.toUpperCase();

  double valueFor(SalaryDistributionMetric metric) => metric.valueIn(this);

  /// Full spoken / tooltip summary with all three statistics named.
  String get semanticSummary => semanticSummaryIn(currency);

  String semanticSummaryIn(String currencyCode) =>
      '$label: Minimum ${CurrencyFormatter.full(min, currencyCode)}, '
      'Average ${CurrencyFormatter.full(average, currencyCode)}, '
      'Maximum ${CurrencyFormatter.full(max, currencyCode)}';

  String get compactSummary => compactSummaryIn(currency);

  String compactSummaryIn(String currencyCode) =>
      'Min ${CurrencyFormatter.compact(min, currencyCode)} · '
      'Avg ${CurrencyFormatter.compact(average, currencyCode)} · '
      'Max ${CurrencyFormatter.compact(max, currencyCode)}';
}

/// A collection of [SalaryDistributionPoint] items sharing one display scale.
class SalaryDistributionDataset {
  SalaryDistributionDataset({
    required List<SalaryDistributionPoint> points,
    String currency = 'INR',
  })  : points = List<SalaryDistributionPoint>.unmodifiable(points),
        currency = currency.toUpperCase();

  final List<SalaryDistributionPoint> points;
  final String currency;

  bool get isEmpty => points.isEmpty;

  /// Lowest minimum across all groups.
  double get minimum => points.isEmpty
      ? 0
      : points.map((SalaryDistributionPoint p) => p.min).reduce(math.min);

  /// Mean of group averages across all groups.
  double get average => points.isEmpty
      ? 0
      : points.fold<double>(
            0,
            (double sum, SalaryDistributionPoint p) => sum + p.average,
          ) /
          points.length;

  /// Highest maximum across all groups.
  double get maximum => points.isEmpty
      ? 0
      : points.map((SalaryDistributionPoint p) => p.max).reduce(math.max);

  double valueFor(SalaryDistributionMetric metric) {
    switch (metric) {
      case SalaryDistributionMetric.minimum:
        return minimum;
      case SalaryDistributionMetric.average:
        return average;
      case SalaryDistributionMetric.maximum:
        return maximum;
    }
  }

  /// Clean rounded axis ceiling above every group's maximum.
  double get axisMax => SalaryDistributionScale.niceAxisMax(maximum);
}

/// Pure scale math shared by M13 bar and range distribution charts.
abstract final class SalaryDistributionScale {
  /// Rounds [maxValue] up to a readable axis ceiling (1 / 1.2 / 1.5 / 2 / ...).
  static double niceAxisMax(double maxValue) {
    if (!maxValue.isFinite || maxValue <= 0) return 1;
    final double exponent = (math.log(maxValue) / math.ln10).floorToDouble();
    final double magnitude = math.pow(10, exponent).toDouble();
    const List<double> multipliers = <double>[
      1,
      1.2,
      1.5,
      2,
      2.5,
      3,
      4,
      5,
      6,
      8,
      10,
    ];
    for (final double mult in multipliers) {
      final double candidate = mult * magnitude;
      if (candidate >= maxValue * (1 - 1e-9)) return candidate;
    }
    return 10 * magnitude;
  }

  /// Fractional position of [value] along `[0, axisMax]`, clamped to `0..1`.
  static double fraction(double value, double axisMax) {
    if (!value.isFinite || !axisMax.isFinite || axisMax <= 0) return 0;
    return (value / axisMax).clamp(0.0, 1.0);
  }

  /// Fractional bar length for [metric] on [point] against [axisMax].
  static double barFraction(
    SalaryDistributionPoint point,
    SalaryDistributionMetric metric,
    double axisMax,
  ) =>
      fraction(point.valueFor(metric), axisMax);
}

/// Offline builders for M13 salary distribution charts.
///
/// Uses only bundled `sample_data.dart` lists and deterministic
/// `MarketBenchmark.rangeFor` figures (converted with fixed offline FX rates
/// when comparing cities with different native currencies). No network calls.
abstract final class SalaryDistributionData {
  static SalaryDistributionPoint fromRange({
    required String id,
    required String label,
    String? shortLabel,
    required SalaryRange range,
    String? targetCurrency,
  }) {
    final String to = (targetCurrency ?? range.currency).toUpperCase();
    final String from = range.currency;
    return SalaryDistributionPoint(
      id: id,
      label: label,
      shortLabel: shortLabel,
      min: MarketBenchmark.convert(range.min, from, to),
      average: MarketBenchmark.convert(range.average, from, to),
      max: MarketBenchmark.convert(range.max, from, to),
      currency: to,
      nativeCurrency: from,
      sampleSize: range.sampleSize,
    );
  }

  static SalaryDistributionDataset datasetFor({
    required SalaryDistributionDimension dimension,
    required JobRole role,
    required Location location,
    required ExperienceRange experience,
    required CompanySize companySize,
  }) {
    final String currency = MarketBenchmark.currencyForLocation(location);
    final List<SalaryDistributionPoint> points = <SalaryDistributionPoint>[];

    switch (dimension) {
      case SalaryDistributionDimension.experience:
        for (final ExperienceRange exp in sampleExperienceRanges) {
          final SalaryRange range = MarketBenchmark.rangeFor(
            role: role,
            location: location,
            experience: exp,
            companySize: companySize,
          );
          points.add(
            fromRange(
              id: 'exp-${exp.minYears}',
              label: exp.displayName,
              shortLabel: _experienceShort(exp),
              range: range,
              targetCurrency: currency,
            ),
          );
        }
      case SalaryDistributionDimension.companySize:
        for (final CompanySize size in sampleCompanySizes) {
          final SalaryRange range = MarketBenchmark.rangeFor(
            role: role,
            location: location,
            experience: experience,
            companySize: size,
          );
          points.add(
            fromRange(
              id: size.id,
              label: size.label,
              shortLabel: _sizeShort(size),
              range: range,
              targetCurrency: currency,
            ),
          );
        }
      case SalaryDistributionDimension.role:
        for (final JobRole r in sampleJobRoles) {
          final SalaryRange range = MarketBenchmark.rangeFor(
            role: r,
            location: location,
            experience: experience,
            companySize: companySize,
          );
          points.add(
            fromRange(
              id: r.id,
              label: r.title,
              shortLabel: _roleShort(r),
              range: range,
              targetCurrency: currency,
            ),
          );
        }
      case SalaryDistributionDimension.city:
        for (final Location loc in sampleLocations) {
          final SalaryRange range = MarketBenchmark.rangeFor(
            role: role,
            location: loc,
            experience: experience,
            companySize: companySize,
          );
          // Convert every city's range into the selected location's currency
          // so all groups share one honest axis scale.
          points.add(
            fromRange(
              id: loc.id,
              label: loc.city,
              shortLabel: loc.city,
              range: range,
              targetCurrency: currency,
            ),
          );
        }
    }

    return SalaryDistributionDataset(points: points, currency: currency);
  }

  /// Default demonstration dataset: Flutter Developer, Bengaluru, by
  /// experience level (INR, four groups).
  static SalaryDistributionDataset defaultDataset() => datasetFor(
        dimension: SalaryDistributionDimension.experience,
        role: sampleFlutterRole,
        location: sampleBengaluru,
        experience: sampleMidExperience,
        companySize: sampleLarge,
      );

  static String _experienceShort(ExperienceRange exp) {
    if (exp.minYears >= 11 || exp.maxYears >= 30) return '${exp.minYears}+y';
    return '${exp.minYears}–${exp.maxYears}y';
  }

  static String _sizeShort(CompanySize size) {
    switch (size.id) {
      case 'size-startup':
        return 'Startup';
      case 'size-mid':
        return 'Mid-size';
      case 'size-large':
        return 'Large';
      case 'size-enterprise':
        return 'Enterprise';
      default:
        return size.label.split(' ').first;
    }
  }

  static String _roleShort(JobRole role) {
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
