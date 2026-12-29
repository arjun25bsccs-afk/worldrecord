import 'dart:math' as math;

import '../models/models.dart';
import 'currency_formatter.dart';
import 'market_benchmark.dart';

/// Clear visual indicator bands for comparing an entered salary with a
/// sample market salary range.
///
/// Classification uses the market range bounds ([SalaryRange.min] and
/// [SalaryRange.max]):
/// - [belowMarket]: salary is below `range.min`.
/// - [marketRange]: salary is inside `[range.min, range.max]` (inclusive).
/// - [aboveMarket]: salary is above `range.max`.
enum MarketSalaryIndicator {
  belowMarket('Below market', 'Below range minimum'),
  marketRange('Market range', 'Within market range'),
  aboveMarket('Above market', 'Above range maximum');

  const MarketSalaryIndicator(this.label, this.tagline);

  /// Human-readable label shown on badges, legends and comparison rows.
  final String label;

  /// Short supporting caption describing where the band sits on the range.
  final String tagline;

  static MarketSalaryIndicator fromSalary(double salary, SalaryRange range) {
    final double safeSalary = salary.isFinite ? math.max(0, salary) : 0;
    if (safeSalary < range.min) return MarketSalaryIndicator.belowMarket;
    if (safeSalary > range.max) return MarketSalaryIndicator.aboveMarket;
    return MarketSalaryIndicator.marketRange;
  }
}

/// Dimension used to build a list of sample market ranges to compare one
/// entered salary against.
enum SalaryComparisonDimension {
  role('Job roles'),
  city('Cities'),
  experience('Experience levels'),
  companySize('Company sizes');

  const SalaryComparisonDimension(this.label);

  final String label;
}

/// A single sample market salary range (already normalized to the entered
/// salary's currency) alongside the user's entered salary and segment.
class MarketRangeComparison {
  const MarketRangeComparison({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.range,
    required this.nativeCurrency,
    required this.salary,
    required this.role,
    required this.location,
    required this.experience,
    required this.companySize,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Market range expressed in the entered salary's currency.
  final SalaryRange range;

  /// Native currency of this market before offline FX conversion (equals
  /// `range.currency` when no conversion was needed).
  final String nativeCurrency;

  /// User's entered annual salary in `range.currency`.
  final double salary;
  final JobRole role;
  final Location location;
  final ExperienceRange experience;
  final CompanySize companySize;

  MarketSalaryIndicator get indicator =>
      MarketSalaryIndicator.fromSalary(salary, range);

  double get differenceFromMedian => salary - range.median;

  double get differencePercent =>
      range.median > 0 ? (differenceFromMedian / range.median) * 100 : 0;

  double get percentile => MarketBenchmark.estimatePercentile(salary, range);

  String get vsMedianLabel {
    final double percent = differencePercent;
    final String sign = percent > 0 ? '+' : '';
    return '$sign${percent.toStringAsFixed(1)}% vs median';
  }

  bool get wasConverted => nativeCurrency.toUpperCase() != range.currency;

  String get rangeBoundsLabel =>
      '${CurrencyFormatter.compact(range.min, range.currency)} – '
      '${CurrencyFormatter.compact(range.max, range.currency)}';
}

/// Pure-Dart math for [SalaryComparisonBar]'s three equal visual zones
/// (Below market · Market range · Above market).
///
/// Zone 1 occupies `[0, 1/3]` (`trackStart` to `range.min`), zone 2 occupies
/// `[1/3, 2/3]` (`range.min` to `range.max`) and zone 3 occupies `[2/3, 1]`
/// (`range.max` to `trackEnd`). Positions are continuous across zone
/// boundaries and clamped to `[0, 1]`.
abstract final class SalaryComparisonTrack {
  static const int zoneCount = 3;

  static double trackStart(SalaryRange range) {
    final double halfSpread =
        range.spread > 0 ? range.spread * 0.5 : range.max * 0.5;
    return math.max(0.0, range.min - halfSpread);
  }

  static double trackEnd(SalaryRange range) {
    final double halfSpread =
        range.spread > 0 ? range.spread * 0.5 : range.max * 0.5;
    return math.max(range.max + halfSpread, trackStart(range) + 1.0);
  }

  static double markerFraction(double salary, SalaryRange range) {
    final double value = salary.isFinite ? math.max(0, salary) : 0;
    if (range.spread <= 0) {
      if (value < range.min) return 0.2;
      if (value > range.max) return 0.8;
      return 0.5;
    }

    final double start = trackStart(range);
    final double end = trackEnd(range);
    const double zoneSpan = 1.0 / zoneCount;

    if (value <= range.min) {
      final double span = math.max(1e-9, range.min - start);
      final double local = ((value - start) / span).clamp(0.0, 1.0);
      return (local * zoneSpan).clamp(0.0, 1.0);
    }
    if (value <= range.max) {
      final double local = ((value - range.min) / range.spread).clamp(0.0, 1.0);
      return (zoneSpan + local * zoneSpan).clamp(0.0, 1.0);
    }

    final double span = math.max(1e-9, end - range.max);
    final double local = ((value - range.max) / span).clamp(0.0, 1.0);
    return (2 * zoneSpan + local * zoneSpan).clamp(0.0, 1.0);
  }

  static double medianFraction(SalaryRange range) =>
      markerFraction(range.median, range);
}

/// Deterministic offline builders for salary comparison ranges.
abstract final class SalaryComparisonData {
  /// Converts all three distribution points into [targetCurrency] using fixed
  /// offline FX rates so a salary is never compared with raw numbers in another
  /// currency.
  static SalaryRange convertRange(SalaryRange range, String targetCurrency) {
    final String to = targetCurrency.toUpperCase();
    if (range.currency.toUpperCase() == to) return range;
    return range.copyWith(
      min: MarketBenchmark.convert(range.min, range.currency, to)
          .roundToDouble(),
      median: MarketBenchmark.convert(range.median, range.currency, to)
          .roundToDouble(),
      max: MarketBenchmark.convert(range.max, range.currency, to)
          .roundToDouble(),
      currency: to,
    );
  }

  static MarketRangeComparison primaryComparison({
    required double salary,
    required JobRole role,
    required Location location,
    required ExperienceRange experience,
    required CompanySize companySize,
  }) {
    final String currency = MarketBenchmark.currencyForLocation(location);
    final SalaryRange nativeRange = MarketBenchmark.rangeFor(
      role: role,
      location: location,
      experience: experience,
      companySize: companySize,
    );
    return MarketRangeComparison(
      id: 'primary',
      title: role.title,
      subtitle:
          '${location.city} · ${experience.displayName} · ${companySize.label}',
      range: convertRange(nativeRange, currency),
      nativeCurrency: nativeRange.currency,
      salary: salary,
      role: role,
      location: location,
      experience: experience,
      companySize: companySize,
    );
  }

  /// Builds the list of market ranges for [dimension], holding the other three
  /// segment filters constant and normalizing every range into the entered
  /// salary's currency.
  static List<MarketRangeComparison> comparisonsFor({
    required SalaryComparisonDimension dimension,
    required double salary,
    required JobRole role,
    required Location location,
    required ExperienceRange experience,
    required CompanySize companySize,
  }) {
    final String targetCurrency = MarketBenchmark.currencyForLocation(location);
    final List<MarketRangeComparison> rows = <MarketRangeComparison>[];

    switch (dimension) {
      case SalaryComparisonDimension.role:
        for (final JobRole r in sampleJobRoles) {
          rows.add(
            _buildRow(
              id: r.id,
              title: r.title,
              subtitle:
                  '${location.city} · ${experience.displayName} · ${companySize.label}',
              role: r,
              location: location,
              experience: experience,
              companySize: companySize,
              salary: salary,
              targetCurrency: targetCurrency,
            ),
          );
        }
      case SalaryComparisonDimension.city:
        for (final Location l in sampleLocations) {
          rows.add(
            _buildRow(
              id: l.id,
              title: l.city,
              subtitle:
                  '${role.title} · ${experience.displayName} · ${companySize.label}',
              role: role,
              location: l,
              experience: experience,
              companySize: companySize,
              salary: salary,
              targetCurrency: targetCurrency,
            ),
          );
        }
      case SalaryComparisonDimension.experience:
        for (final ExperienceRange e in sampleExperienceRanges) {
          rows.add(
            _buildRow(
              id: 'exp-${e.minYears}',
              title: e.displayName,
              subtitle:
                  '${role.title} · ${location.city} · ${companySize.label}',
              role: role,
              location: location,
              experience: e,
              companySize: companySize,
              salary: salary,
              targetCurrency: targetCurrency,
            ),
          );
        }
      case SalaryComparisonDimension.companySize:
        for (final CompanySize s in sampleCompanySizes) {
          rows.add(
            _buildRow(
              id: s.id,
              title: s.label,
              subtitle:
                  '${role.title} · ${location.city} · ${experience.displayName}',
              role: role,
              location: location,
              experience: experience,
              companySize: s,
              salary: salary,
              targetCurrency: targetCurrency,
            ),
          );
        }
    }

    return rows;
  }

  static MarketRangeComparison _buildRow({
    required String id,
    required String title,
    required String subtitle,
    required JobRole role,
    required Location location,
    required ExperienceRange experience,
    required CompanySize companySize,
    required double salary,
    required String targetCurrency,
  }) {
    final SalaryRange nativeRange = MarketBenchmark.rangeFor(
      role: role,
      location: location,
      experience: experience,
      companySize: companySize,
    );
    final String nativeCurrency = nativeRange.currency;
    final bool converted = nativeCurrency.toUpperCase() != targetCurrency;
    return MarketRangeComparison(
      id: id,
      title: title,
      subtitle: converted
          ? '$subtitle · shown in $targetCurrency (native $nativeCurrency)'
          : '$subtitle ($targetCurrency)',
      range: convertRange(nativeRange, targetCurrency),
      nativeCurrency: nativeCurrency,
      salary: salary,
      role: role,
      location: location,
      experience: experience,
      companySize: companySize,
    );
  }

  /// Plain-language explanation of where [salary] sits inside [range].
  static String describePosition(double salary, SalaryRange range) {
    final String currency = range.currency;
    final MarketSalaryIndicator band =
        MarketSalaryIndicator.fromSalary(salary, range);
    switch (band) {
      case MarketSalaryIndicator.belowMarket:
        final double gap = (range.min - salary).clamp(0, double.infinity);
        return '${CurrencyFormatter.full(gap, currency)} below the '
            '${CurrencyFormatter.full(range.min, currency)} market minimum.';
      case MarketSalaryIndicator.marketRange:
        return 'Inside the ${CurrencyFormatter.full(range.min, currency)} – '
            '${CurrencyFormatter.full(range.max, currency)} market range.';
      case MarketSalaryIndicator.aboveMarket:
        final double gap = (salary - range.max).clamp(0, double.infinity);
        return '${CurrencyFormatter.full(gap, currency)} above the '
            '${CurrencyFormatter.full(range.max, currency)} market maximum.';
    }
  }
}
