import 'parsing.dart';

/// Pay frequency for a [SalaryRange] or [SalaryEntry].
enum SalaryPeriod {
  yearly('yearly', 'Annual'),
  monthly('monthly', 'Monthly'),
  hourly('hourly', 'Hourly');

  const SalaryPeriod(this.value, this.label);

  final String value;
  final String label;

  static SalaryPeriod fromJson(Object? value) {
    if (value is SalaryPeriod) return value;
    final normalized = parseString(value).toLowerCase();
    for (final period in SalaryPeriod.values) {
      if (period.value == normalized || period.label.toLowerCase() == normalized) {
        return period;
      }
    }
    switch (normalized) {
      case 'year':
      case 'annual':
      case 'annually':
      case 'yr':
        return SalaryPeriod.yearly;
      case 'month':
      case 'mo':
        return SalaryPeriod.monthly;
      case 'hr':
        return SalaryPeriod.hourly;
      default:
        return SalaryPeriod.yearly;
    }
  }

  String toJson() => value;
}

/// Distribution of market compensation for a role/market slice.
class SalaryRange {
  const SalaryRange({
    this.min = 0.0,
    this.max = 0.0,
    this.median = 0.0,
    this.currency = 'USD',
    this.period = SalaryPeriod.yearly,
    this.sampleSize = 0,
    this.updatedAt,
  });

  const factory SalaryRange.empty() = SalaryRange;

  factory SalaryRange.fromJson(Map<String, dynamic>? json) {
    final data = parseMap(json);
    var min = parseDouble(data['min']);
    var max = parseDouble(data['max']);
    if (min < 0) min = 0;
    if (max < min) max = min;
    var median = parseDouble(data['median']);
    if (median <= 0 || median < min || median > max) {
      median = (min + max) / 2;
    }
    final currency = parseString(data['currency'], 'USD').toUpperCase();
    return SalaryRange(
      min: min,
      max: max,
      median: median,
      currency: currency,
      period: SalaryPeriod.fromJson(data['period']),
      sampleSize: parseInt(data['sampleSize']).clamp(0, 100000000),
      updatedAt: parseDateTime(data['updatedAt']),
    );
  }

  final double min;
  final double max;
  final double median;
  final String currency;
  final SalaryPeriod period;
  final int sampleSize;
  final DateTime? updatedAt;

  bool get isValid => max > 0 && max >= min;

  double get average => (min + max) / 2;

  double get spread => max - min;

  bool contains(double amount) => amount >= min && amount <= max;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'min': min,
        'max': max,
        'median': median,
        'currency': currency,
        'period': period.toJson(),
        'sampleSize': sampleSize,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  SalaryRange copyWith({
    double? min,
    double? max,
    double? median,
    String? currency,
    SalaryPeriod? period,
    int? sampleSize,
    DateTime? updatedAt,
    bool clearUpdatedAt = false,
  }) {
    final nextMin = min ?? this.min;
    var nextMax = max ?? this.max;
    if (nextMax < nextMin) nextMax = nextMin;
    var nextMedian = median ?? this.median;
    if (nextMedian < nextMin || nextMedian > nextMax) {
      nextMedian = (nextMin + nextMax) / 2;
    }
    return SalaryRange(
      min: nextMin,
      max: nextMax,
      median: nextMedian,
      currency: currency ?? this.currency,
      period: period ?? this.period,
      sampleSize: sampleSize ?? this.sampleSize,
      updatedAt: clearUpdatedAt ? null : (updatedAt ?? this.updatedAt),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SalaryRange &&
          min == other.min &&
          max == other.max &&
          median == other.median &&
          currency == other.currency &&
          period == other.period &&
          sampleSize == other.sampleSize &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
        min,
        max,
        median,
        currency,
        period,
        sampleSize,
        updatedAt,
      );

  @override
  String toString() =>
      'SalaryRange($currency ${min.toStringAsFixed(0)}–${max.toStringAsFixed(0)} ${period.value})';
}
