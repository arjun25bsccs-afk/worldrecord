import 'dart:math' as math;

import '../models/models.dart';

/// A single point on a salary trend series.
class SalaryTrendPoint {
  const SalaryTrendPoint({required this.label, required this.median});

  final String label;
  final double median;
}

/// Deterministic offline salary benchmarks, FX conversions and trend series.
///
/// Shared by Benchmark, Compare and Trends screens so sample market math lives
/// in exactly one place and never hits the network. All figures are illustrative
/// sample data.
abstract final class MarketBenchmark {
  /// Illustrative offline FX units per 1 USD (no live rates are fetched).
  static const Map<String, double> unitsPerUsd = <String, double>{
    'USD': 1.0,
    'INR': 84.0,
    'GBP': 0.8,
    'EUR': 0.92,
  };

  static const String fxSummary =
      'Illustrative offline FX · 1 USD = ₹84 · £1 = ₹105';

  /// Supported display currencies for comparison conversion.
  static const List<String> supportedCurrencies = <String>[
    'INR',
    'USD',
    'GBP',
  ];

  static const Map<String, String> _currencyByLocationId = <String, String>{
    'loc-bengaluru': 'INR',
    'loc-london': 'GBP',
    'loc-remote': 'USD',
  };

  static const Map<String, Map<String, double>> _roleMedians =
      <String, Map<String, double>>{
    'role-flutter': <String, double>{
      'INR': 1650000,
      'GBP': 68000,
      'USD': 138000,
    },
    'role-backend': <String, double>{
      'INR': 2350000,
      'GBP': 92000,
      'USD': 172000,
    },
    'role-designer': <String, double>{
      'INR': 1380000,
      'GBP': 58000,
      'USD': 112000,
    },
  };

  static const Map<int, double> _experienceMultipliers = <int, double>{
    0: 0.72,
    3: 1.0,
    6: 1.35,
    11: 1.7,
  };

  static const Map<String, double> _sizeMultipliers = <String, double>{
    'size-startup': 0.88,
    'size-mid': 0.95,
    'size-large': 1.0,
    'size-enterprise': 1.15,
  };

  static const Map<String, double> _roleAnnualGrowth = <String, double>{
    'role-flutter': 0.086,
    'role-backend': 0.072,
    'role-designer': 0.051,
  };

  static const List<String> _monthShort = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String currencyForLocation(Location location) =>
      _currencyByLocationId[location.id] ?? 'USD';

  /// Converts [amount] between currencies using fixed offline demo rates.
  static double convert(double amount, String fromCurrency, String toCurrency) {
    final String from = fromCurrency.toUpperCase();
    final String to = toCurrency.toUpperCase();
    if (from == to) return amount;
    final double fromUnits = unitsPerUsd[from] ?? 1.0;
    final double toUnits = unitsPerUsd[to] ?? 1.0;
    return (amount / fromUnits) * toUnits;
  }

  /// Builds a deterministic market [SalaryRange] for a filter combination.
  ///
  /// The default combination (Flutter Developer, Bengaluru, 3–5 years, Large)
  /// reproduces [sampleInrRange] exactly (₹12L / ₹16.5L / ₹22L, 148 samples).
  static SalaryRange rangeFor({
    required JobRole role,
    required Location location,
    ExperienceRange experience = sampleMidExperience,
    CompanySize companySize = sampleLarge,
  }) {
    final String currency = currencyForLocation(location);
    final Map<String, double>? medians = _roleMedians[role.id];
    final double baseMedian = medians?[currency] ??
        medians?.values.first ??
        (currency == 'INR' ? 1500000 : (currency == 'GBP' ? 65000 : 130000));

    final double expMult = _experienceMultipliers[experience.minYears] ?? 1.0;
    final double sizeMult = _sizeMultipliers[companySize.id] ?? 1.0;
    final double step = currency == 'INR' ? 10000.0 : 500.0;

    final double median =
        ((baseMedian * expMult * sizeMult) / step).round() * step;
    final double min =
        math.max(step, (median * (12 / 16.5) / step).round() * step);
    final double max =
        math.max(median + step, (median * (22 / 16.5) / step).round() * step);

    final int roleIndex =
        math.max(0, sampleJobRoles.indexWhere((JobRole r) => r.id == role.id));
    final int locationIndex =
        sampleLocations.indexWhere((Location l) => l.id == location.id);
    final int expIndex = sampleExperienceRanges.indexWhere(
      (ExperienceRange e) => e.minYears == experience.minYears,
    );
    final int sizeIndex = sampleCompanySizes.indexWhere(
      (CompanySize s) => s.id == companySize.id,
    );

    final int rawSamples = 148 +
        roleIndex * 21 -
        math.max(0, locationIndex) * 34 -
        (math.max(0, expIndex) - 1) * 38 +
        (math.max(0, sizeIndex) - 2) * 19;
    final int sampleSize = rawSamples.clamp(12, 280);

    return SalaryRange(
      min: min.toDouble(),
      max: max.toDouble(),
      median: median.toDouble(),
      currency: currency,
      period: SalaryPeriod.yearly,
      sampleSize: sampleSize,
      updatedAt: sampleGeneratedAt,
    );
  }

  /// Estimates a 1–99 market percentile for [pay] inside [range].
  static double estimatePercentile(double pay, SalaryRange range) {
    if (range.median <= 0) return 50;
    double percentile;
    if (pay <= range.min) {
      percentile = range.min > 0 ? 10 * (pay / range.min) : 10;
    } else if (pay <= range.median) {
      final double span = math.max(1, range.median - range.min);
      percentile = 10 + 40 * ((pay - range.min) / span);
    } else if (pay <= range.max) {
      final double span = math.max(1, range.max - range.median);
      percentile = 50 + 40 * ((pay - range.median) / span);
    } else {
      percentile = 90 + 9 * ((pay - range.max) / range.max);
    }
    return percentile.clamp(1.0, 99.0).roundToDouble();
  }

  /// Builds a [BenchmarkResult] for an annual compensation [pay] amount.
  static BenchmarkResult resultFor({
    required JobRole role,
    required Location location,
    required double pay,
    ExperienceRange experience = sampleMidExperience,
    CompanySize companySize = sampleLarge,
  }) {
    final SalaryRange range = rangeFor(
      role: role,
      location: location,
      experience: experience,
      companySize: companySize,
    );
    final double safePay = math.max(0, pay);
    return BenchmarkResult(
      entry: SalaryEntry(
        id: 'local-benchmark',
        role: role,
        location: location,
        experience: experience,
        companySize: companySize,
        baseSalary: safePay,
        bonus: 0,
        equity: 0,
        currency: range.currency,
        period: SalaryPeriod.yearly,
        recordedAt: sampleGeneratedAt,
      ),
      range: range,
      percentile: estimatePercentile(safePay, range),
      sampleSize: range.sampleSize,
      generatedAt: sampleGeneratedAt,
      tips: sampleNegotiationTips,
    );
  }

  /// Baseline annual median growth rate (decimal, e.g. `0.0803`) for [role]
  /// in [location] before any segment-specific adjustment.
  static double annualGrowthFor({
    required JobRole role,
    required Location location,
  }) =>
      (_roleAnnualGrowth[role.id] ?? 0.06) +
      (location.costOfLivingIndex - 1.0) * 0.015;

  /// Deterministic salary trend series ending at the current segment median.
  ///
  /// [months] is typically 6, 12 or 36 (36 months renders 12 quarterly points).
  /// [experience], [companySize], [annualRateOverride] and [phaseKey] default to
  /// the original mid-career large-company trajectory so existing callers are
  /// unaffected; M14 segment comparisons vary them per group.
  static List<SalaryTrendPoint> trendSeries({
    required JobRole role,
    required Location location,
    int months = 12,
    ExperienceRange experience = sampleMidExperience,
    CompanySize companySize = sampleLarge,
    double? annualRateOverride,
    String? phaseKey,
  }) {
    final SalaryRange currentRange = rangeFor(
      role: role,
      location: location,
      experience: experience,
      companySize: companySize,
    );
    final double currentMedian = currentRange.median;
    final double annualRate =
        annualRateOverride != null && annualRateOverride.isFinite
            ? annualRateOverride
            : annualGrowthFor(role: role, location: location);
    final double phase =
        (_stableHash(phaseKey ?? '${role.id}|${location.id}') % 360) *
            math.pi /
            180;
    final double growthBase = math.max(0.05, 1 + annualRate);

    final int count;
    final double stepYears;
    final List<String> labels = <String>[];
    if (months <= 6) {
      count = 6;
      stepYears = 1 / 12;
      // Ending Dec 2026 (sampleGeneratedAt): Jul..Dec.
      for (int i = 0; i < count; i++) {
        final int monthIndex = (6 + i) % 12;
        labels.add(_monthShort[monthIndex]);
      }
    } else if (months <= 12) {
      count = 12;
      stepYears = 1 / 12;
      labels.addAll(_monthShort);
    } else {
      count = 12;
      stepYears = 0.25;
      for (int year = 24; year <= 26; year++) {
        for (int q = 1; q <= 4; q++) {
          labels.add('Q$q $year');
        }
      }
    }

    final List<SalaryTrendPoint> points = <SalaryTrendPoint>[];
    for (int i = 0; i < count; i++) {
      final int stepsBack = count - 1 - i;
      final double factor =
          math.pow(growthBase, stepsBack * stepYears).toDouble();
      final double wobble =
          stepsBack == 0 ? 1.0 : 1.0 + math.sin(phase + i * 1.3) * 0.007;
      points.add(
        SalaryTrendPoint(
          label: labels[i],
          median:
              stepsBack == 0 ? currentMedian : currentMedian / factor * wobble,
        ),
      );
    }
    return points;
  }

  static String periodLabel(int months) {
    if (months <= 6) return '6 months';
    if (months <= 12) return '1 year';
    return '3 years';
  }

  /// Percentage change from the first to the last point of [points].
  static double changePercent(List<SalaryTrendPoint> points) {
    if (points.length < 2 || points.first.median <= 0) return 0;
    return ((points.last.median - points.first.median) / points.first.median) *
        100;
  }

  static int _stableHash(String value) {
    int hash = 0;
    for (final int unit in value.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return hash;
  }
}
